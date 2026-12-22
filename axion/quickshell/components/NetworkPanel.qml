import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import "../services"

Rectangle {
    id: panelRoot
    width: 360
    height: mainLayout.implicitHeight + 32
    radius: 16
    border.color: "#313244"
    border.width: 1
    clip: false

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

    NetworkService { id: netService }

    property string expandedSsid: ""
    property string passwordDraft: ""

    Behavior on height { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

    function strengthIcon(signal) {
        if (signal >= 80) return "󰤨";
        if (signal >= 60) return "󰤥";
        if (signal >= 40) return "󰤢";
        if (signal >= 20) return "󰤟";
        return "󰤯";
    }

    Component.onCompleted: {
        netService.wifiPolling = true;
        netService.refreshStatus();
        netService.refreshWifiList();
    }
    Component.onDestruction: netService.wifiPolling = false

    ColumnLayout {
        id: mainLayout
        anchors.fill: parent
        anchors.margins: 16
        spacing: 14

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
                    text: netService.primaryType === "ethernet" ? "󰈀"
                        : (netService.primaryType === "wifi" ? panelRoot.strengthIcon(netService.signalStrength) : "󰤭")
                    color: netService.primaryType === "none" ? "#a6adc8" : "#89b4fa"
                    font.pixelSize: 18
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: "Rede"
                    color: "#cdd6f4"
                    font.pixelSize: 16
                    font.bold: true
                }
                Text {
                    text: {
                        if (netService.primaryType === "ethernet") return "Conectado via cabo";
                        if (netService.primaryType === "wifi") return "Conectado a " + netService.ssid;
                        return "Sem conexão";
                    }
                    color: "#a6adc8"
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            Text {
                text: "󰑐"
                color: refreshArea.containsMouse ? "#89b4fa" : "#a6adc8"
                font.pixelSize: 16
                RotationAnimation on rotation {
                    running: netService.scanning
                    loops: Animation.Infinite
                    from: 0; to: 360
                    duration: 900
                }
                Behavior on color { ColorAnimation { duration: 120 } }
                MouseArea {
                    id: refreshArea
                    anchors.fill: parent
                    anchors.margins: -8
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: netService.scan()
                }
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: "#313244" }

        // ================= CONNECTION ERROR =================
        Rectangle {
            Layout.fillWidth: true
            visible: netService.connectError !== ""
            height: visible ? errText.implicitHeight + 16 : 0
            radius: 10
            color: "#3a2430"
            border.color: "#f38ba8"
            border.width: 1

            Text {
                id: errText
                anchors.fill: parent
                anchors.margins: 8
                text: netService.connectError
                color: "#f38ba8"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }

        // ================= ETHERNET CARD =================
        Rectangle {
            Layout.fillWidth: true
            visible: netService.ethernetIface !== ""
            height: 56
            radius: 12
            color: "#232334"

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                Text { text: "󰈀"; color: "#a6e3a1"; font.pixelSize: 18 }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    Text { text: "Conexão cabeada"; color: "#cdd6f4"; font.pixelSize: 13; font.bold: true }
                    Text {
                        text: netService.ipAddress !== "" ? netService.ipAddress : netService.ethernetConnName
                        color: "#a6adc8"; font.pixelSize: 11
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 8
                    Layout.preferredHeight: 8
                    radius: 4
                    color: "#a6e3a1"
                }
            }
        }

        // ================= WI-FI TOGGLE =================
        RowLayout {
            Layout.fillWidth: true
            visible: netService.hasWifiDevice
            spacing: 10

            Text { text: "󰖩"; color: "#cdd6f4"; font.pixelSize: 16 }
            Text {
                text: "Wi-Fi"
                color: "#cdd6f4"
                font.pixelSize: 14
                font.bold: true
                Layout.fillWidth: true
            }

            // Custom toggle pill
            Rectangle {
                Layout.preferredWidth: 44
                Layout.preferredHeight: 24
                radius: 12
                color: netService.wifiEnabled ? "#89b4fa" : "#313244"
                Behavior on color { ColorAnimation { duration: 150 } }

                Rectangle {
                    width: 18; height: 18
                    radius: 9
                    color: "#1e1e2e"
                    anchors.verticalCenter: parent.verticalCenter
                    x: netService.wifiEnabled ? parent.width - width - 3 : 3
                    Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: netService.toggleWifi()
                }
            }
        }

        // ================= NO WIFI ADAPTER =================
        Text {
            Layout.fillWidth: true
            visible: !netService.hasWifiDevice
            text: "Nenhum adaptador Wi-Fi encontrado"
            color: "#6c7086"
            font.pixelSize: 12
            horizontalAlignment: Text.AlignHCenter
        }

        // ================= WI-FI LIST =================
        ColumnLayout {
            Layout.fillWidth: true
            visible: netService.hasWifiDevice && netService.wifiEnabled
            spacing: 6

            Text {
                visible: netService.wifiNetworks.length === 0 && !netService.scanning
                text: "Nenhuma rede encontrada"
                color: "#6c7086"
                font.pixelSize: 12
                Layout.alignment: Qt.AlignHCenter
            }

            ListView {
                id: wifiListView
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(contentHeight, 240)
                clip: true
                interactive: contentHeight > height
                boundsBehavior: Flickable.StopAtBounds
                spacing: 4
                model: netService.wifiNetworks

                delegate: Item {
                    id: rowItem
                    width: wifiListView.width
                    height: rowCol.implicitHeight

                    property bool expanded: panelRoot.expandedSsid === modelData.ssid
                    property bool needsPassword: modelData.secured && !modelData.known && !modelData.active

                    ColumnLayout {
                        id: rowCol
                        width: parent.width
                        spacing: 6

                        Rectangle {
                            Layout.fillWidth: true
                            height: 44
                            radius: 10
                            color: modelData.active ? "#2a3548" : (rowMouse.containsMouse ? "#282838" : "transparent")
                            border.color: modelData.active ? "#89b4fa" : "transparent"
                            border.width: 1
                            Behavior on color { ColorAnimation { duration: 120 } }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 8

                                Text {
                                    text: panelRoot.strengthIcon(modelData.signal)
                                    color: modelData.active ? "#89b4fa" : "#cdd6f4"
                                    font.pixelSize: 16
                                }

                                Text {
                                    text: modelData.ssid
                                    color: "#cdd6f4"
                                    font.pixelSize: 13
                                    font.bold: modelData.active
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    visible: modelData.secured
                                    text: "󰌾"
                                    color: "#a6adc8"
                                    font.pixelSize: 12
                                }

                                Text {
                                    visible: rowItem.connectingThis
                                    text: "󰑐"
                                    color: "#89b4fa"
                                    font.pixelSize: 14
                                    RotationAnimation on rotation {
                                        running: rowItem.connectingThis
                                        loops: Animation.Infinite
                                        from: 0; to: 360
                                        duration: 800
                                    }
                                }

                                Text {
                                    visible: modelData.active
                                    text: "Desconectar"
                                    color: disconnectArea.containsMouse ? "#f38ba8" : "#a6adc8"
                                    font.pixelSize: 11
                                    Behavior on color { ColorAnimation { duration: 120 } }
                                    MouseArea {
                                        id: disconnectArea
                                        anchors.fill: parent
                                        anchors.margins: -6
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: netService.disconnectWifi()
                                    }
                                }
                            }

                            MouseArea {
                                id: rowMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                enabled: !modelData.active
                                onClicked: {
                                    if (rowItem.needsPassword) {
                                        panelRoot.expandedSsid = rowItem.expanded ? "" : modelData.ssid;
                                        panelRoot.passwordDraft = "";
                                    } else {
                                        netService.connectToNetwork(modelData, "");
                                    }
                                }
                            }
                        }

                        // Inline password prompt for secured/unknown networks
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.leftMargin: 8
                            Layout.rightMargin: 8
                            visible: rowItem.expanded && rowItem.needsPassword
                            spacing: 8

                            TextField {
                                id: pwField
                                Layout.fillWidth: true
                                placeholderText: "Senha da rede"
                                echoMode: TextInput.Password
                                color: "#cdd6f4"
                                font.pixelSize: 13
                                onAccepted: connectBtn.doConnect()

                                background: Rectangle {
                                    radius: 8
                                    color: "#181825"
                                    border.color: pwField.activeFocus ? "#89b4fa" : "#313244"
                                    border.width: 1
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Item { Layout.fillWidth: true }

                                Rectangle {
                                    id: cancelBtn
                                    Layout.preferredWidth: 72
                                    Layout.preferredHeight: 28
                                    radius: 8
                                    color: cancelArea.containsMouse ? "#313244" : "transparent"
                                    border.color: "#313244"
                                    border.width: 1
                                    Behavior on color { ColorAnimation { duration: 120 } }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "Cancelar"
                                        color: "#cdd6f4"
                                        font.pixelSize: 11
                                    }
                                    MouseArea {
                                        id: cancelArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: panelRoot.expandedSsid = ""
                                    }
                                }

                                Rectangle {
                                    id: connectBtn
                                    Layout.preferredWidth: 84
                                    Layout.preferredHeight: 28
                                    radius: 8
                                    color: connectArea.containsMouse ? "#a6c8fb" : "#89b4fa"
                                    Behavior on color { ColorAnimation { duration: 120 } }

                                    function doConnect() {
                                        if (pwField.text.length === 0) return;
                                        netService.connectToNetwork(modelData, pwField.text);
                                        panelRoot.expandedSsid = "";
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "Conectar"
                                        color: "#1e1e2e"
                                        font.pixelSize: 11
                                        font.bold: true
                                    }
                                    MouseArea {
                                        id: connectArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: connectBtn.doConnect()
                                    }
                                }
                            }
                        }
                    }

                    property bool connectingThis: netService.connecting && netService.connectingSsid === modelData.ssid
                }
            }
        }
    }
}
