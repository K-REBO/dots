import QtQuick
import Quickshell.Io

// タッチパッドの多指スワイプを libinput debug-events から読み取る。
// Hyprlandはスワイプ中の進行量をIPC/Luaイベントで公開しないため、
// libinputを直接読んでバー側の追従アニメーションに使う。
// (Hyprland自身のジェスチャー処理とは独立。確定/取り消しはHyprland側の結果に従う)
Item {
    id: root

    property int fingers: 3

    // スワイプ中か
    readonly property bool swiping: _swiping
    // BEGINからの水平方向の累積移動量(unaccelerated)。左が負
    readonly property real dx: _dx

    signal began()
    signal ended()

    property bool _swiping: false
    property real _dx: 0

    // タッチパッドのイベントだけを読む (キー入力やマウス移動で QML を起こさない)。
    // event 番号は起動ごとに変わり得るので、libinput に最初に一度だけ探させる。
    // 見つからなければ従来どおり全デバイスを読む
    property var _touchpad: []

    Process {
        id: _find
        running: true
        command: ["bash", "-c",
            "libinput list-devices 2>/dev/null | awk '/^Device:/{t=tolower($0) ~ /touchpad/} t && /^Kernel:/{print $2}'"]
        stdout: SplitParser {
            onRead: data => { if (data.trim()) root._touchpad.push(data.trim()) }
        }
        // push は QML のバインディングを再評価させないので、command は起動直前に組み立てる
        onExited: {
            _proc.command = ["stdbuf", "-oL", "libinput", "debug-events"]
                .concat(root._touchpad.length > 0 ? ["--device", root._touchpad[0]] : [])
            _proc.running = true
        }
    }

    Process {
        id: _proc
        running: false
        // パイプ接続だと行バッファされず遅延するためstdbufで行バッファにする
        stdout: SplitParser {
            onRead: data => root._handle(data)
        }
        onExited: _restart.start()
    }

    Timer {
        id: _restart
        interval: 3000
        onTriggered: _proc.running = true
    }

    // 例: " event11  GESTURE_SWIPE_UPDATE   2  +0.294s\t3 -0.88/ 0.29 (-0.88/ 0.29 unaccelerated)"
    // 正の値は "( 0.00/-0.29" のように括弧の後ろにスペースが入る点に注意
    readonly property var _re:
        /GESTURE_SWIPE_(BEGIN|UPDATE|END)\s+(?:\d+\s+)?\+[\d.]+s\s+(\d+)(?:\s+-?[\d.]+\/\s*-?[\d.]+\s+\(\s*(-?[\d.]+)\/\s*(-?[\d.]+)\s+unaccelerated)?/

    function _handle(line) {
        if (line.indexOf("GESTURE_SWIPE_") < 0) return
        const m = _re.exec(line)
        if (!m || parseInt(m[2]) !== fingers) return

        switch (m[1]) {
        case "BEGIN":
            _dx = 0
            _swiping = true
            began()
            break
        case "UPDATE":
            if (_swiping && m[3] !== undefined) _dx += parseFloat(m[3])
            break
        case "END":
            if (_swiping) {
                _swiping = false
                ended()
            }
            break
        }
    }
}
