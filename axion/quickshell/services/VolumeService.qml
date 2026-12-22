import QtQuick
import Quickshell.Io

Item {
    id: root

    // ---- Bar icon (unchanged behaviour) ----
    property string volumeText: "󰖁 --%"

    // ---- Output (sink) ----
    property int outputVolume: 0
    property bool outputMuted: false
    property string outputDeviceName: ""
    property string outputDeviceLabel: "—"
    property var sinks: []

    // ---- Input (source) ----
    property int inputVolume: 0
    property bool inputMuted: false
    property string inputDeviceName: ""
    property string inputDeviceLabel: "—"
    property var sources: []

    function refresh() {
        volProcess.running = false;
        volProcess.running = true;
        refreshDevices();
    }

    function refreshDevices() {
        infoProcess.running = false;
        infoProcess.running = true;
        sinksProcess.running = false;
        sinksProcess.running = true;
        sourcesProcess.running = false;
        sourcesProcess.running = true;
    }

    function increase() {
        adjustProcess.running = false;
        adjustProcess.command = ["wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SINK@", "5%+"];
        adjustProcess.running = true;
    }

    function decrease() {
        adjustProcess.running = false;
        adjustProcess.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%-"];
        adjustProcess.running = true;
    }

    function toggleMute() {
        adjustProcess.running = false;
        adjustProcess.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"];
        adjustProcess.running = true;
    }

    function toggleInputMute() {
        adjustProcess.running = false;
        adjustProcess.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle"];
        adjustProcess.running = true;
    }

    function setOutputVolume(pct) {
        pct = Math.max(0, Math.min(150, Math.round(pct)));
        root.outputVolume = pct;
        setOutputProcess.command = ["pactl", "set-sink-volume", "@DEFAULT_SINK@", pct + "%"];
        setOutputProcess.running = false;
        setOutputProcess.running = true;
    }

    function setInputVolume(pct) {
        pct = Math.max(0, Math.min(150, Math.round(pct)));
        root.inputVolume = pct;
        setInputProcess.command = ["pactl", "set-source-volume", "@DEFAULT_SOURCE@", pct + "%"];
        setInputProcess.running = false;
        setInputProcess.running = true;
    }

    function selectOutputDevice(name) {
        // Set the default and also move streams that are already playing,
        // otherwise apps keep sounding on the old device.
        selectOutputProcess.command = ["bash", "-c",
            'pactl set-default-sink "$1" && for i in $(pactl list short sink-inputs | cut -f1); do pactl move-sink-input "$i" "$1"; done',
            "_", name];
        selectOutputProcess.running = false;
        selectOutputProcess.running = true;
    }

    function selectInputDevice(name) {
        selectInputProcess.command = ["bash", "-c",
            'pactl set-default-source "$1" && for i in $(pactl list short source-outputs | cut -f1); do pactl move-source-output "$i" "$1"; done',
            "_", name];
        selectInputProcess.running = false;
        selectInputProcess.running = true;
    }

    function _parseInfo(text) {
        const lines = text.split("\n");
        for (const line of lines) {
            if (line.indexOf("Default Sink:") === 0) {
                root.outputDeviceName = line.substring("Default Sink:".length).trim();
            } else if (line.indexOf("Default Source:") === 0) {
                root.inputDeviceName = line.substring("Default Source:".length).trim();
            }
        }
    }

    function _parseDevices(text, isSource) {
        const blocks = text.split(/\n(?=(?:Sink|Source) #)/);
        const list = [];

        for (const block of blocks) {
            const nameMatch = block.match(/\n\tName: (.+)/);
            const descMatch = block.match(/\n\tDescription: (.+)/);
            const muteMatch = block.match(/\n\tMute: (yes|no)/);
            const volMatch = block.match(/Volume:.*?(\d+)%/);
            if (!nameMatch) continue;

            const name = nameMatch[1].trim();
            if (isSource && name.indexOf(".monitor") !== -1) continue;

            list.push({
                name: name,
                description: descMatch ? descMatch[1].trim() : name,
                muted: muteMatch ? muteMatch[1] === "yes" : false,
                volume: volMatch ? parseInt(volMatch[1], 10) : 0
            });
        }

        if (isSource) {
            root.sources = list;
        } else {
            root.sinks = list;
        }

        root._recomputeActive();
    }

    function _recomputeActive() {
        for (const s of root.sinks) {
            if (s.name === root.outputDeviceName) {
                root.outputVolume = s.volume;
                root.outputMuted = s.muted;
                root.outputDeviceLabel = s.description;
                break;
            }
        }
        for (const s of root.sources) {
            if (s.name === root.inputDeviceName) {
                root.inputVolume = s.volume;
                root.inputMuted = s.muted;
                root.inputDeviceLabel = s.description;
                break;
            }
        }
    }

    Process {
        id: volProcess
        command: ["bash", "-c", "~/.config/quickshell/scripts/get_volume.sh"]
        stdout: SplitParser {
            onRead: data => { root.volumeText = data }
        }
    }

    Process {
        id: adjustProcess
        onExited: root.refresh()
    }

    Process {
        id: infoProcess
        command: ["pactl", "info"]
        stdout: StdioCollector {
            onStreamFinished: root._parseInfo(text)
        }
    }

    Process {
        id: sinksProcess
        command: ["pactl", "list", "sinks"]
        stdout: StdioCollector {
            onStreamFinished: root._parseDevices(text, false)
        }
    }

    Process {
        id: sourcesProcess
        command: ["pactl", "list", "sources"]
        stdout: StdioCollector {
            onStreamFinished: root._parseDevices(text, true)
        }
    }

    Process {
        id: setOutputProcess
        onExited: root.refreshDevices()
    }

    Process {
        id: setInputProcess
        onExited: root.refreshDevices()
    }

    Process {
        id: selectOutputProcess
        onExited: root.refreshDevices()
    }

    Process {
        id: selectInputProcess
        onExited: root.refreshDevices()
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            volProcess.running = false;
            volProcess.running = true;
        }
    }

    Timer {
        id: devicePollTimer
        interval: 2000
        running: false
        repeat: true
        onTriggered: root.refreshDevices()
    }

    property alias devicePolling: devicePollTimer.running

    Component.onCompleted: root.refresh()
}
