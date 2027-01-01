import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

ShellRoot {
  PanelWindow {
    id: win
    visible: false
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    Rectangle {
      anchors.centerIn: parent; width: 600; height: 400; color: "#2b0a00"
      TextInput { id: input; x: 10; y: 10; width: 580; focus: true; color: "#ffffff"; font.pixelSize: 16; font.family: "DejaVu Sans" }
      ListView {
        x: 10; y: 40; width: 580; height: 350; clip: true
        model: DesktopEntries.applications.values.filter(e => e.name.toLowerCase().includes(input.text.toLowerCase()))
        delegate: Text { required property var modelData; text: modelData.name; color: "#ffffff"; font.pixelSize: 14; font.family: "DejaVu Sans" }
      }
    }
  }
  IpcHandler { target: "launcher"; function toggle(): void { win.visible = !win.visible } }
}
