import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import "../services"

Rectangle {
    id: panelRoot
    width: 340
    height: mainLayout.implicitHeight + 32
    radius: 16
    border.color: "#313244"
    border.width: 1

    gradient: Gradient {
        GradientStop { position: 0.0; color: "#1e1e2e" }
        GradientStop { position: 1.0; color: "#181825" }
    }

    layer.enabled: true
    layer.effect: DropShadow {
        transparentBorder: true
        horizontalOffset: 0
        verticalOffset: 8
        radius: 22
        samples: 45
        color: "#80000000"
    }

    signal closeRequested

    focus: true
    Keys.onEscapePressed: panelRoot.closeRequested()

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onClicked: panelRoot.closeRequested()
    }

    VolumeService { id: volService }

    Behavior on height { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

    function outputIcon() {
        if (volService.outputMuted) return "󰝟";
        if (volService.outputVolume >= 70) return "󰕾";
        if (volService.outputVolume >= 30) return "󰖀";
        if (volService.outputVolume > 0) return "󰕿";
        return "󰸈";
    }

    Component.onCompleted: {
        volService.devicePolling = true;
        volService.refreshDevices();
    }
    Component.onDestruction: volService.devicePolling = false

    ColumnLayout {
        id: mainLayout
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // ================= HEADER =================
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 40
                Layout.preferredHeight: 40
                radius: 12
                color: "#313244"

                Text {
                    anchors.centerIn: parent
                    text: panelRoot.outputIcon()
                    color: volService.outputMuted ? "#f38ba8" : "#89b4fa"
                    font.pixelSize: 18
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text { text: "Som"; color: "#cdd6f4"; font.pixelSize: 16; font.bold: true }
                Text {
                    text: volService.outputDeviceLabel
                    color: "#a6adc8"
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: "#313244" }

        // ================= OUTPUT =================
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text { text: "󰕾"; color: "#cdd6f4"; font.pixelSize: 14 }
                Text { text: "Saída"; color: "#cdd6f4"; font.pixelSize: 13; font.bold: true; Layout.fillWidth: true }
                Text {
                    text: volService.outputMuted ? "Sem áudio" : volService.outputVolume + "%"
                    color: "#a6adc8"
                    font.pixelSize: 12
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: panelRoot.outputIcon()
                    color: muteOutArea.containsMouse ? "#89b4fa" : "#cdd6f4"
                    font.pixelSize: 18
                    Behavior on color { ColorAnimation { duration: 120 } }
                    MouseArea {
                        id: muteOutArea
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: volService.toggleMute()
                    }
                }

                Slider {
                    id: outSlider
                    Layout.fillWidth: true
                    from: 0
                    to: 150
                    value: volService.outputVolume
                    onMoved: volService.setOutputVolume(value)

                    background: Rectangle {
                        x: outSlider.leftPadding
                        y: outSlider.topPadding + outSlider.availableHeight / 2 - height / 2
                        width: outSlider.availableWidth
                        height: 4
                        radius: 2
                        color: "#313244"

                        Rectangle {
                            width: outSlider.visualPosition * parent.width
                            height: parent.height
                            radius: 2
                            color: volService.outputMuted ? "#6c7086" : "#89b4fa"
                        }

                        // 100% marker
                        Rectangle {
                            visible: outSlider.to > 100
                            x: (100 / outSlider.to) * parent.width - width / 2
                            width: 2
                            height: parent.height
                            color: "#181825"
                        }
                    }

                    handle: Rectangle {
                        x: outSlider.leftPadding + outSlider.visualPosition * (outSlider.availableWidth - width)
                        y: outSlider.topPadding + outSlider.availableHeight / 2 - height / 2
                        width: 14
                        height: 14
                        radius: 7
                        color: "#cdd6f4"
                        border.color: "#89b4fa"
                        border.width: outSlider.pressed ? 2 : 0
                        scale: outSlider.pressed ? 1.15 : 1.0
                        Behavior on scale { NumberAnimation { duration: 100 } }
                    }
                }
            }

            // Output device list
            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 26
                spacing: 4
                visible: volService.sinks.length > 1

                Repeater {
                    model: volService.sinks
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        height: 34
                        radius: 8
                        color: modelData.name === volService.outputDeviceName ? "#2a3548" : (outDevArea.containsMouse ? "#282838" : "transparent")
                        Behavior on color { ColorAnimation { duration: 120 } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8

                            Text {
                                text: modelData.name === volService.outputDeviceName ? "󰄬" : "󰐊"
                                color: modelData.name === volService.outputDeviceName ? "#89b4fa" : "transparent"
                                font.pixelSize: 12
                                Layout.preferredWidth: 14
                            }
                            Text {
                                text: modelData.description
                                color: "#cdd6f4"
                                font.pixelSize: 12
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        MouseArea {
                            id: outDevArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: volService.selectOutputDevice(modelData.name)
                        }
                    }
                }
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: "#313244" }

        // ================= INPUT =================
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text { text: "󰍬"; color: "#cdd6f4"; font.pixelSize: 14 }
                Text { text: "Entrada"; color: "#cdd6f4"; font.pixelSize: 13; font.bold: true; Layout.fillWidth: true }
                Text {
                    text: volService.inputMuted ? "Sem áudio" : volService.inputVolume + "%"
                    color: "#a6adc8"
                    font.pixelSize: 12
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: volService.inputMuted ? "󰍭" : "󰍬"
                    color: muteInArea.containsMouse ? "#89b4fa" : "#cdd6f4"
                    font.pixelSize: 18
                    Behavior on color { ColorAnimation { duration: 120 } }
                    MouseArea {
                        id: muteInArea
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: volService.toggleInputMute()
                    }
                }

                Slider {
                    id: inSlider
                    Layout.fillWidth: true
                    from: 0
                    to: 100
                    value: volService.inputVolume
                    onMoved: volService.setInputVolume(value)

                    background: Rectangle {
                        x: inSlider.leftPadding
                        y: inSlider.topPadding + inSlider.availableHeight / 2 - height / 2
                        width: inSlider.availableWidth
                        height: 4
                        radius: 2
                        color: "#313244"

                        Rectangle {
                            width: inSlider.visualPosition * parent.width
                            height: parent.height
                            radius: 2
                            color: volService.inputMuted ? "#6c7086" : "#a6e3a1"
                        }
                    }

                    handle: Rectangle {
                        x: inSlider.leftPadding + inSlider.visualPosition * (inSlider.availableWidth - width)
                        y: inSlider.topPadding + inSlider.availableHeight / 2 - height / 2
                        width: 14
                        height: 14
                        radius: 7
                        color: "#cdd6f4"
                        border.color: "#a6e3a1"
                        border.width: inSlider.pressed ? 2 : 0
                        scale: inSlider.pressed ? 1.15 : 1.0
                        Behavior on scale { NumberAnimation { duration: 100 } }
                    }
                }
            }

            // Input device list
            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 26
                spacing: 4
                visible: volService.sources.length > 1

                Repeater {
                    model: volService.sources
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        height: 34
                        radius: 8
                        color: modelData.name === volService.inputDeviceName ? "#2a3d33" : (inDevArea.containsMouse ? "#282838" : "transparent")
                        Behavior on color { ColorAnimation { duration: 120 } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8

                            Text {
                                text: modelData.name === volService.inputDeviceName ? "󰄬" : "󰐊"
                                color: modelData.name === volService.inputDeviceName ? "#a6e3a1" : "transparent"
                                font.pixelSize: 12
                                Layout.preferredWidth: 14
                            }
                            Text {
                                text: modelData.description
                                color: "#cdd6f4"
                                font.pixelSize: 12
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        MouseArea {
                            id: inDevArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: volService.selectInputDevice(modelData.name)
                        }
                    }
                }
            }
        }
    }
}
