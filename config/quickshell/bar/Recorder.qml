import QtQuick
import QtQuick.Layouts
import ".."
import Quickshell
import Quickshell.Io

RowLayout {
    id: root
    spacing: Theme.paddingSm

    // toggle_recorder.sh が録画中だけ開始時刻 (UNIX 秒) を書き込むファイル。
    // 空なら録画していない。ポーリングせず、変化を監視する
    readonly property string _statePath:
        Quickshell.env("XDG_RUNTIME_DIR") + "/wf-recorder.start"

    property int    _start:    0
    property int    _now:      0
    readonly property bool   recording: _start > 0
    readonly property string elapsed: {
        if (!recording) return ""
        const s = Math.max(0, _now - _start)
        return String(Math.floor(s / 60)).padStart(2, "0") + ":" + String(s % 60).padStart(2, "0")
    }

    function _tick() { _now = Math.floor(Date.now() / 1000) }

    // 存在しないファイルは監視できないため、先に作ってから読み込む
    // (touch は中身を消さないので、録画中にリロードしても状態が残る)
    property var _init: Process {
        command: ["touch", root._statePath]
        running: true
        onExited: _state.path = root._statePath
    }

    property var _file: FileView {
        id: _state
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            root._tick()
            root._start = parseInt(text()) || 0
        }
    }

    Timer {
        interval: 1000; repeat: true
        running:  root.recording
        onTriggered: root._tick()
    }

    // 点滅するドット
    Rectangle {
        width: 8; height: 8; radius: 4
        color: Theme.red

        SequentialAnimation on opacity {
            running: root.recording; loops: Animation.Infinite
            NumberAnimation { to: 0.2; duration: 600; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1.0; duration: 600; easing.type: Easing.InOutSine }
        }
    }

    Text {
        text:           root.elapsed
        font.family:    Theme.fontFamily
        font.pixelSize: Theme.fontSm
        color:          Theme.red
    }
}
