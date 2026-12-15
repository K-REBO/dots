pragma Singleton

import QtQuick
import Quickshell.Io

// /proc を直接読む (bash を起動しない)。
// 従来と同じく 3 秒ごとに、1 秒間の CPU 使用率を測る
QtObject {
    id: root

    property int  cpuPercent: 0
    property int  memPercent: 0
    property real memUsedGb:  0.0
    property real memTotalGb: 0.0

    property var _stat:    FileView { path: "/proc/stat";    blockLoading: true }
    property var _meminfo: FileView { path: "/proc/meminfo"; blockLoading: true }

    // 先頭行 (cpu ...) から [全フィールドの合計, idle] を返す
    function _readCpu() {
        _stat.reload()
        const f = _stat.text().split("\n")[0].trim().split(/\s+/).slice(1).map(Number)
        return { total: f.reduce((a, b) => a + b, 0), idle: f[3] }
    }

    property var _first: null

    function refresh() {
        _first = _readCpu()
        _second.start()
    }

    property var _second: Timer {
        interval: 1000
        onTriggered: {
            const a = root._first, b = root._readCpu()
            const dt = b.total - a.total, di = b.idle - a.idle
            root.cpuPercent = dt > 0 ? Math.floor((dt - di) * 100 / dt) : 0

            _meminfo.reload()
            const m = {}
            for (const line of _meminfo.text().split("\n")) {
                const p = line.split(":")
                if (p.length === 2) m[p[0]] = parseInt(p[1])
            }
            const used = Math.max(0, m.MemTotal - m.MemFree - m.Buffers - m.Cached - m.SReclaimable)
            root.memPercent = Math.floor(used * 100 / m.MemTotal)
            root.memUsedGb  = Math.round(used        / 1048576 * 10) / 10
            root.memTotalGb = Math.round(m.MemTotal  / 1048576 * 10) / 10
        }
    }

    property var _timer: Timer {
        interval: 3000; repeat: true; running: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
