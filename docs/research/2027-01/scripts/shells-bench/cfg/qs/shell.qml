import Quickshell
import Quickshell.I3
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts

ShellRoot {
  Variants {
    model: Quickshell.screens
    PanelWindow {
      required property var modelData
      screen: modelData
      anchors { top: true; left: true; right: true }
      implicitHeight: 30
      color: "#2b0a00"
      RowLayout {
        anchors.fill: parent
        Row {
          spacing: 6
          Repeater {
            model: I3.workspaces
            Text { required property var modelData; text: modelData.name; color: modelData.focused ? "#ff6a00" : "#ffffff"; font.family: "DejaVu Sans"; font.pixelSize: 13 }
          }
        }
        Item { Layout.fillWidth: true }
        Text { id: clock; color: "#ffffff"; font.family: "DejaVu Sans"; font.pixelSize: 13; text: Qt.formatDateTime(new Date(), "HH:mm:ss") }
        Item { Layout.fillWidth: true }
        Row {
          Repeater { model: SystemTray.items; Text { required property var modelData; text: "•"; color: "#ffffff" } }
        }
      }
      Timer { interval: 1000; running: true; repeat: true; onTriggered: clock.text = Qt.formatDateTime(new Date(), "HH:mm:ss") }
    }
  }
}
