import QtQuick

Text {
    id: timeText
    color: "#dde3f5"
    font.family: "Red Hat Mono"
    font.pixelSize: 13
    font.weight: Font.DemiBold
    anchors.verticalCenter: parent.verticalCenter

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: timeText.text = Qt.formatTime(new Date(), "hh:mm ap")
    }

    Component.onCompleted: timeText.text = Qt.formatTime(new Date(), "hh:mm ap")
}
