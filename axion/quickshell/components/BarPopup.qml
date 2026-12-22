// components/BarPopup.qml — base de todos os painéis da barra.
// Qualquer painel declarado como BarPopup automaticamente:
//   - fecha ao clicar em qualquer lugar fora dos painéis (HyprlandFocusGrab no shell.qml)
//   - fecha os outros painéis quando é aberto (apenas um aberto por vez)
import QtQuick
import Quickshell
import "../services"

PopupWindow {
    id: popup

    visible: false
    color: "transparent"

    onVisibleChanged: if (visible) PopupManager.closeAll(popup)

    Component.onCompleted: PopupManager.register(popup)
    Component.onDestruction: PopupManager.unregister(popup)
}
