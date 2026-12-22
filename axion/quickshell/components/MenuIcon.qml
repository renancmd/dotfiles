import QtQuick

Item {
  id: menuBtn

  implicitWidth: 26
  implicitHeight: 22

  scale: hoverArea.pressed ? 0.92 : 1.0
  Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

  Text {
    text: "󰍜"
    color: hoverArea.containsMouse ? "#f5c2d0" : "#dde3f5"
    font.pixelSize: 15
    anchors.centerIn: parent

    Behavior on color { ColorAnimation { duration: 150 } }
  }

  MouseArea {
    id: hoverArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: sysMenuPopup.visible = !sysMenuPopup.visible
  }
}
