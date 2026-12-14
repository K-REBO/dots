pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    property bool open:        false
    property real pillWidth:   0
    property real marginRight: 0

    // ── CPU使用率の内訳（% は全コア合計を100とした値）──────────────
    property bool ready:      false
    property real total:      0
    property real ioWait:     0
    property real other:      0
    property var  processes:  []   // [{ name, percent, count, detail }] 使用率の高い順

    // 開くたびに測り直すので、前回の古い内訳は見せない
    onOpenChanged: if (open) { ready = false; processes = [] }

    // 集計自体が負荷にならないよう、ドロップダウンを開いている間だけ動かす
    property var _proc: Process {
        command: ["gawk", "-f", Quickshell.shellPath("services/cputop.awk")]
        running: root.open
        stdout: SplitParser {
            onRead: line => {
                const p = line.split("\t")
                if (p.length < 3) return
                const list = []
                for (let i = 3; i + 3 < p.length; i += 4)
                    list.push({
                        name:    p[i],
                        percent: parseFloat(p[i + 1]) || 0,
                        count:   parseInt(p[i + 2]) || 1,
                        detail:  p[i + 3],
                    })
                root.total     = parseFloat(p[0]) || 0
                root.ioWait    = parseFloat(p[1]) || 0
                root.other     = parseFloat(p[2]) || 0
                root.processes = list
                root.ready     = true
            }
        }
    }
}
