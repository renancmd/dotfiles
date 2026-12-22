// components/MonitorChip.qml — monitor selector chip used by the Wallpapers tab
import QtQuick

Rectangle {
  id: chip
  property string label: ""
  property bool isActive: false
  signal clicked()

  implicitWidth: chipText.implicitWidth + 20
  implicitHeight: 26
  radius: 13
  color: isActive ? "#313244" : (chipHover.containsMouse ? "#232336" : "transparent")
  border.color: isActive ? "#89b4fa" : "#313244"
  border.width: 1

  Behavior on color { ColorAnimation { duration: 150 } }
  Behavior on border.color { ColorAnimation { duration: 150 } }

  Text {
    id: chipText
    anchors.centerIn: parent
    text: chip.label
    color: chip.isActive ? "#cdd6f4" : "#a6adc8"
    font.pixelSize: 12
    font.bold: chip.isActive
  }

  MouseArea {
    id: chipHover
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: chip.clicked()
  }
}
