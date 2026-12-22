import QtQuick
import Quickshell.Hyprland

Row {
  spacing: 4

  Repeater {
    model: 5

    Rectangle {
      id: wsPill

      property bool isActive: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === (index + 1)

      width: isActive ? 40 : 26
      height: 22
      radius: height / 2
      anchors.verticalCenter: parent ? parent.verticalCenter : undefined

      color: isActive ? "#8c9a6a7c" : (hoverArea.containsMouse ? "#2c3247" : "transparent")

      Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
      Behavior on color { ColorAnimation { duration: 160 } }

      Text {
	text: index + 1
	anchors.centerIn: parent
	color: isActive ? "#f5e0e6" : (hoverArea.containsMouse ? "#dde3f5" : "#99a2c0")
	font.family: "Red Hat Mono"
	font.weight: isActive ? Font.Bold : Font.DemiBold
	font.pixelSize: 12

	Behavior on color { ColorAnimation { duration: 160 } }
      }

      MouseArea {
	id: hoverArea
	anchors.fill: parent
	hoverEnabled: true
	cursorShape: Qt.PointingHandCursor
	onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + (index + 1) + " })")
      }
    }
  }
}
