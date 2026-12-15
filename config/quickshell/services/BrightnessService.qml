pragma Singleton

import QtQuick
import Quickshell.Io

// バックライトの sysfs を直接読む (プロセス起動なし)。
// brightnessctl などの書き込みは inotify で即座に検知し、
// 検知できない変更 (カーネル側の自動調整など) に備えて 3 秒ごとにも読み直す
QtObject {
    id: root

    property int percent: 100

    // amdgpu_bl0/1 のように起動ごとに名前が変わり得るので、最初に一度だけ探す
    property string _dir: ""

    property var _find: Process {
        command: ["bash", "-c", "ls -d /sys/class/backlight/*/ 2>/dev/null | head -1"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                root._dir = line.trim().replace(/\/$/, "")
                root.refresh()
            }
        }
    }

    property var _cur: FileView {
        path:          root._dir ? root._dir + "/brightness" : ""
        watchChanges:  true
        blockLoading:  true
        onFileChanged: root.refresh()
    }
    property var _max: FileView {
        path:         root._dir ? root._dir + "/max_brightness" : ""
        blockLoading: true
    }

    function refresh() {
        if (!_dir) return
        _cur.reload()
        _max.reload()
        const c = parseInt(_cur.text()), m = parseInt(_max.text())
        if (m > 0 && !isNaN(c)) percent = Math.round(c * 100 / m)
    }

    function setPercent(val) {
        _set.command = ["brightnessctl", "s",
            Math.max(1, Math.min(100, Math.round(val))) + "%"]
        _set.running = true
    }

    function change(delta) {
        const sign = delta >= 0 ? "+" : ""
        _change.command = ["brightnessctl", "s", sign + Math.abs(delta) + "%"]
        _change.running = true
    }

    property var _set:    Process { running: false; onExited: root.refresh() }
    property var _change: Process { running: false; onExited: root.refresh() }

    property var _timer: Timer {
        interval: 3000; repeat: true; running: true
        onTriggered: root.refresh()
    }
}
