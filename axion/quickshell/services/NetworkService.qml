import QtQuick
import Quickshell.Io

Item {
    id: root

    // ---- Bar icon (unchanged behaviour) ----
    property string networkIcon: "󰤭"

    // ---- Status summary ----
    property string primaryType: "none"     // "wifi" | "ethernet" | "none"
    property bool hasWifiDevice: false
    property bool wifiEnabled: false
    property string wifiIface: ""

    property string ssid: ""
    property int signalStrength: 0
    property string ipAddress: ""

    property string ethernetIface: ""
    property string ethernetConnName: ""

    // ---- Wi-Fi network list ----
    property var wifiNetworks: []
    property var _knownWifiNames: []
    property bool scanning: false

    // ---- Connection feedback ----
    property bool connecting: false
    property string connectingSsid: ""
    property string connectError: ""

    function refreshIcon() {
        netProcess.running = false;
        netProcess.running = true;
    }

    function refreshStatus() {
        statusProcess.running = false;
        statusProcess.running = true;
        knownProcess.running = false;
        knownProcess.running = true;
    }

    function scan() {
        root.scanning = true;
        wifiListProcess.command = ["nmcli", "-t", "--escape", "no", "-f", "IN-USE,SIGNAL,SECURITY,SSID", "device", "wifi", "list", "--rescan", "yes"];
        wifiListProcess.running = false;
        wifiListProcess.running = true;
    }

    function refreshWifiList() {
        wifiListProcess.command = ["nmcli", "-t", "--escape", "no", "-f", "IN-USE,SIGNAL,SECURITY,SSID", "device", "wifi", "list"];
        wifiListProcess.running = false;
        wifiListProcess.running = true;
    }

    function toggleWifi() {
        wifiToggleProcess.command = ["nmcli", "radio", "wifi", root.wifiEnabled ? "off" : "on"];
        wifiToggleProcess.running = false;
        wifiToggleProcess.running = true;
    }

    function connectToNetwork(network, password) {
        root.connecting = true;
        root.connectingSsid = network.ssid;
        root.connectError = "";

        let cmd;
        if (password && password.length > 0) {
            cmd = ["nmcli", "device", "wifi", "connect", network.ssid, "password", password];
        } else if (network.known) {
            cmd = ["nmcli", "connection", "up", "id", network.ssid];
        } else {
            cmd = ["nmcli", "device", "wifi", "connect", network.ssid];
        }

        connectProcess.command = cmd;
        connectProcess.running = false;
        connectProcess.running = true;
    }

    function disconnectWifi() {
        if (!root.wifiIface) return;
        disconnectProcess.command = ["nmcli", "device", "disconnect", root.wifiIface];
        disconnectProcess.running = false;
        disconnectProcess.running = true;
    }

    function forgetNetwork(ssid) {
        forgetProcess.command = ["nmcli", "connection", "delete", "id", ssid];
        forgetProcess.running = false;
        forgetProcess.running = true;
    }

    function _afterAction() {
        refreshStatus();
        refreshWifiList();
        refreshIcon();
    }

    function _parseStatus(text) {
        const lines = text.trim().split("\n").filter(l => l.length > 0);
        let eth = null, wifiConn = null, wifiDev = "", hasWifi = false;

        for (const line of lines) {
            const parts = line.split(":");
            if (parts.length < 4) continue;
            const dev = parts[0], type = parts[1], state = parts[2], conn = parts.slice(3).join(":");

            if (type === "wifi") {
                hasWifi = true;
                wifiDev = dev;
                if (state === "connected") wifiConn = conn;
            } else if (type === "ethernet" && state === "connected") {
                eth = { dev, conn };
            }
        }

        root.hasWifiDevice = hasWifi;
        root.wifiIface = wifiDev;

        if (eth) {
            root.primaryType = "ethernet";
            root.ethernetIface = eth.dev;
            root.ethernetConnName = eth.conn;
            ipProcess.command = ["nmcli", "-g", "IP4.ADDRESS", "device", "show", eth.dev];
            ipProcess.running = false;
            ipProcess.running = true;
        } else {
            root.ethernetIface = "";
            root.ethernetConnName = "";
        }

        if (wifiConn) {
            root.primaryType = eth ? root.primaryType : "wifi";
            root.ssid = wifiConn;
            if (!eth) {
                ipProcess.command = ["nmcli", "-g", "IP4.ADDRESS", "device", "show", wifiDev];
                ipProcess.running = false;
                ipProcess.running = true;
            }
        } else {
            root.ssid = "";
            if (!eth) {
                root.primaryType = "none";
                root.ipAddress = "";
            }
        }
    }

    function _parseKnown(text) {
        const lines = text.trim().split("\n").filter(l => l.length > 0);
        const names = [];
        for (const line of lines) {
            const idx = line.lastIndexOf(":");
            if (idx === -1) continue;
            const type = line.substring(idx + 1);
            if (type === "802-11-wireless") {
                names.push(line.substring(0, idx));
            }
        }
        root._knownWifiNames = names;
    }

    function _parseWifiList(text) {
        const lines = text.trim().split("\n").filter(l => l.length > 0);
        const map = {};

        for (const line of lines) {
            const parts = line.split(":");
            if (parts.length < 4) continue;
            const inUse = parts[0].indexOf("*") !== -1;
            const signal = parseInt(parts[1], 10) || 0;
            const security = parts[2];
            const ssid = parts.slice(3).join(":");
            if (!ssid) continue;

            const known = root._knownWifiNames.indexOf(ssid) !== -1;
            const existing = map[ssid];
            if (!existing || signal > existing.signal) {
                map[ssid] = {
                    ssid: ssid,
                    signal: signal,
                    secured: security !== "" && security !== "--",
                    active: inUse,
                    known: known
                };
            }
            if (inUse && map[ssid]) map[ssid].active = true;
        }

        let list = Object.keys(map).map(k => map[k]);
        list.sort((a, b) => {
            if (a.active !== b.active) return a.active ? -1 : 1;
            return b.signal - a.signal;
        });

        root.wifiNetworks = list;
        if (list.length > 0 && list[0].active) {
            root.signalStrength = list[0].signal;
        }
        root.scanning = false;
    }

    // ---- Processes ----

    Process {
        id: netProcess
        command: ["bash", "-c", "~/.config/quickshell/scripts/get_network.sh"]
        stdout: SplitParser {
            onRead: data => { root.networkIcon = data }
        }
    }

    Process {
        id: statusProcess
        command: ["nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "device", "status"]
        stdout: StdioCollector {
            onStreamFinished: root._parseStatus(text)
        }
    }

    Process {
        id: knownProcess
        command: ["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show"]
        stdout: StdioCollector {
            onStreamFinished: root._parseKnown(text)
        }
    }

    Process {
        id: ipProcess
        stdout: StdioCollector {
            onStreamFinished: root.ipAddress = text ? text.trim().split("\n")[0] : ""
        }
    }

    Process {
        id: wifiListProcess
        stdout: StdioCollector {
            onStreamFinished: root._parseWifiList(text)
        }
        onExited: (exitCode, exitStatus) => { root.scanning = false }
    }

    Process {
        id: wifiToggleProcess
        onExited: (exitCode, exitStatus) => {
            wifiRadioProcess.running = false;
            wifiRadioProcess.running = true;
        }
    }

    Process {
        id: wifiRadioProcess
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.wifiEnabled = text.trim() === "enabled";
                root._afterAction();
            }
        }
    }

    Process {
        id: connectProcess
        stderr: StdioCollector {
            id: connectStderr
        }
        onExited: (exitCode, exitStatus) => {
            root.connecting = false;
            root.connectingSsid = "";
            if (exitCode !== 0) {
                let msg = connectStderr.text ? connectStderr.text.trim() : "Falha ao conectar";
                root.connectError = msg.split("\n")[0];
                errorClearTimer.restart();
            }
            root._afterAction();
        }
    }

    Process {
        id: disconnectProcess
        onExited: (exitCode, exitStatus) => root._afterAction()
    }

    Process {
        id: forgetProcess
        onExited: (exitCode, exitStatus) => root._afterAction()
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: {
            root.refreshIcon();
            root.refreshStatus();
        }
    }

    Timer {
        id: errorClearTimer
        interval: 5000
        repeat: false
        onTriggered: root.connectError = ""
    }

    Timer {
        id: wifiPollTimer
        interval: 8000
        running: false
        repeat: true
        onTriggered: root.refreshWifiList()
    }

    property alias wifiPolling: wifiPollTimer.running

    Component.onCompleted: {
        netProcess.running = true;
        refreshStatus();
        wifiRadioProcess.running = true;
    }
}
