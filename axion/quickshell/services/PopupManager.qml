// services/PopupManager.qml — registro global dos painéis da barra (BarPopup).
// Cada BarPopup se registra sozinho; o shell.qml usa isso para fechar
// todos os painéis ao clicar fora e manter apenas um aberto por vez.
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: manager

    property var popups: []

    readonly property var openPopups: popups.filter(p => p && p.visible)

    function register(p) {
        if (popups.indexOf(p) === -1) popups = popups.concat([p]);
    }

    function unregister(p) {
        popups = popups.filter(x => x !== p);
    }

    function closeAll(except) {
        for (const p of popups) {
            if (p && p !== except) p.visible = false;
        }
    }
}
