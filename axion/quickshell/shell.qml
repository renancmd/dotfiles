import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Qt5Compat.GraphicalEffects

import "components"
import "services"

ShellRoot {
    id: root

    // ===================== PAINÉIS (fechar ao clicar fora) =====================
    // Todo BarPopup se registra no PopupManager e entra automaticamente nessa lógica.
    HyprlandFocusGrab {
        id: popupGrab
        // A barra fica na lista para que seus botões continuem funcionando com um painel aberto.
        // Todos os painéis ficam sempre na lista: se só os abertos entrassem, o grab seria
        // criado antes de a janela do painel existir e cliques dentro dele contariam como "fora".
        windows: [barWindow].concat(PopupManager.popups)
        active: false
        onCleared: PopupManager.closeAll(null)
    }

    // Ativa o grab só depois que o painel foi mapeado pelo compositor
    Timer {
        id: grabDelay
        interval: 50
        onTriggered: popupGrab.active = PopupManager.openPopups.length > 0
    }

    Connections {
        target: PopupManager
        function onOpenPopupsChanged() {
            if (PopupManager.openPopups.length > 0) {
                grabDelay.restart();
            } else {
                grabDelay.stop();
                popupGrab.active = false;
            }
        }
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            launcherPopup.visible = !launcherPopup.visible;
        }
    }

    IpcHandler {
        target: "devtest"

        function net(): void { networkPopup.visible = !networkPopup.visible; }
        function vol(): void { volumePopup.visible = !volumePopup.visible; }
    }

    PanelWindow {
        id: barWindow
        screen: Quickshell.screens.find(s => s.model.includes("VG27AQ")) ?? Quickshell.screens[0]
        anchors {
            top: true
            left: true
            right: true
        }
        margins {
            top: 6
            left: 12
            right: 12
        }
        height: 30
        color: "transparent"

        // Cápsula "pill" compacta, translúcida e totalmente arredondada (estilo da referência)
        component Capsule: Rectangle {
            property int padding: 16
            radius: height / 2
            color: "#e61c2133"
        }

        // Tipografia monoespaçada usada em toda a barra
        component BarText: Text {
            color: "#dde3f5"
            font.family: "Red Hat Mono"
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }

        Item {
            anchors.fill: parent

            // Clique em área vazia da barra (fora dos botões) também fecha os painéis
            MouseArea {
                anchors.fill: parent
                onClicked: PopupManager.closeAll(null)
            }

            // ===================== ESQUERDA =====================
            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                height: parent.height
                spacing: 10

                Capsule {
                    height: parent.height
                    width: archIcon.implicitWidth + padding * 2

                    ArchIcon {
                        id: archIcon
                        anchors.centerIn: parent
                    }
                }

                Capsule {
                    height: parent.height
                    width: leftGroup.implicitWidth + padding

                    RowLayout {
                        id: leftGroup
                        anchors.centerIn: parent
                        spacing: 10

                        Workspaces {
                            id: centerGroup
                            Layout.alignment: Qt.AlignVCenter
                        }

                        MediaComponent {
                            id: mediaButton
                            Layout.alignment: Qt.AlignVCenter
                            Layout.rightMargin: 6
                            onClicked: mediaPopup.visible = !mediaPopup.visible
                        }
                    }
                }
            }

            // ===================== CENTRO =====================
            Capsule {
                height: parent.height
                width: clockRow.implicitWidth + padding * 2
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter

                Row {
                    id: clockRow
                    anchors.centerIn: parent
                    spacing: 8

                    BarText {
                        text: "󰥔"
                        font.pixelSize: 14
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Clock {
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            // ===================== DIREITA =====================
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: parent.height
                spacing: 10

                Capsule {
                    height: parent.height
                    width: rightGroup.implicitWidth + padding * 2

                    RowLayout {
                        id: rightGroup
                        anchors.centerIn: parent
                        spacing: 14

                        NetworkIcon {
                            id: networkButton
                            Layout.alignment: Qt.AlignVCenter
                            onClicked: {
                                volumePopup.visible = false;
                                networkPopup.visible = !networkPopup.visible;
                            }
                        }
                        VolumeIcon {
                            id: volumeButton
                            Layout.alignment: Qt.AlignVCenter
                            onClicked: {
                                networkPopup.visible = false;
                                volumePopup.visible = !volumePopup.visible;
                            }
                        }
                    }
                }

                Capsule {
                    height: parent.height
                    width: menuButton.implicitWidth + padding

                    MenuIcon {
                        id: menuButton
                        anchors.centerIn: parent
                    }
                }
            }
        }
    }

    BarPopup {
        id: sysMenuPopup
        width: menuWidget.width
        height: menuWidget.height

        anchor {
            item: menuButton
            edges: Edges.Bottom | Edges.Left
            gravity: Edges.Bottom | Edges.Right
            margins.top: 10
        }

        // Puxa o foco assim que a janela se torna visível
        onVisibleChanged: {
            if (visible) {
                menuWidget.forceActiveFocus();
            }
        }

        MenuWidget {
            id: menuWidget
            // Esconde o menu quando o widget pede para fechar (Esc ou Botão Direito)
            onCloseRequested: sysMenuPopup.visible = false
        }
    }

    BarPopup {
        id: networkPopup
        width: networkPanel.width
        height: networkPanel.height

        anchor {
            item: networkButton
            edges: Edges.Bottom | Edges.Left
            gravity: Edges.Bottom | Edges.Right
            margins.top: 10
        }

        onVisibleChanged: {
            if (visible) {
                networkPanel.forceActiveFocus();
            }
        }

        NetworkPanel {
            id: networkPanel
            onCloseRequested: networkPopup.visible = false
        }
    }

    BarPopup {
        id: volumePopup
        width: volumePanel.width
        height: volumePanel.height

        anchor {
            item: volumeButton
            edges: Edges.Bottom | Edges.Left
            gravity: Edges.Bottom | Edges.Right
            margins.top: 10
        }

        onVisibleChanged: {
            if (visible) {
                volumePanel.forceActiveFocus();
            }
        }

        VolumePanel {
            id: volumePanel
            onCloseRequested: volumePopup.visible = false
        }
    }

    BarPopup {
        id: mediaPopup
        width: mediaWidget.width
        height: mediaWidget.height

        anchor {
            item: mediaButton
            edges: Edges.Bottom | Edges.Left
            gravity: Edges.Bottom | Edges.Right
            margins.top: 10
        }

        MediaWidget {
            id: mediaWidget
        }
    }

    PanelWindow {
        id: launcherPopup
        visible: false
        screen: barWindow.screen

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        Rectangle {
            anchors.fill: parent
            color: "transparent"

            MouseArea {
                anchors.fill: parent
                onClicked: launcherPopup.visible = false
            }
        }

        Launcher {
            id: launcher
            anchors.centerIn: parent
            onCloseRequested: launcherPopup.visible = false
        }

        Shortcut {
            sequence: "esc"
            onActivated: launcherPopup.visible = false
        }
    }
}
