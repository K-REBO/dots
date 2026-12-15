import QtQuick
import QtQuick.Layouts
import ".."
import "../services"

// ── RunCat ウィジェット（pill + dropdown 一体型）──────────────────────
//
// CPU負荷に応じて走る速度が変わる猫。ホバーすると下に展開し、何がCPUを
// 使っているかを起動元のコマンド単位で表示する。pill の右端を基準に左へ広がる。
// 猫は右端に固定し、展開してもカーソル下から動かさない。枠は DropdownPill が描く。
DropdownPill {
    id: root

    readonly property real _spriteSize: Theme.pillH - 8

    open:           RunCatState.open
    onHoverChanged: (hovered) => RunCatState.open = hovered
    collapsedWidth: _spriteSize + 20
    expandedWidth:  320
    radius:         Theme.radiusWs

    // CPU使用率に応じた枠線（50%以上で黄色、80%以上で赤）
    borderColor: Theme.loadColor(SystemStatsService.cpuPercent)
    borderWidth: SystemStatsService.cpuPercent >= 50 ? 2 : (open ? 1 : 0)

    // 内訳の幅は展開後の値で固定し、開閉中に文字が詰まって見えるのを防ぐ
    dropMargin: Theme.paddingMd
    dropWidth:  expandedWidth - Theme.paddingMd * 2

    // ── ピル行: 猫（右端固定）+ 展開時のみCPU使用率 ────────────
    pill: Item {
        anchors.fill: parent

        Text {
            anchors {
                left:           parent.left
                leftMargin:     Theme.paddingMd
                verticalCenter: _sprite.verticalCenter
            }
            readonly property real percent:
                RunCatState.ready ? RunCatState.total : SystemStatsService.cpuPercent
            text:           "CPU " + Math.round(percent) + "%"
            font.family:    Theme.fontFamily
            font.pixelSize: Theme.fontSm
            font.bold:      true
            color:          Theme.loadColor(percent)
            opacity:        RunCatState.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
        }

        Item {
            id: _sprite
            anchors {
                top:         parent.top
                topMargin:   (Theme.pillH - height) / 2
                right:       parent.right
                rightMargin: 10
            }
            width:  root._spriteSize
            height: root._spriteSize

            Image {
                id: _image
                anchors.fill: parent
                source:       "../assets/runcat/frame_" + String(RunCatService.frameIndex).padStart(3, "0") + ".png"
                fillMode:     Image.PreserveAspectFit
                smooth:       true

                property bool _everReady: false
                onStatusChanged: if (status === Image.Ready) _everReady = true
            }

            // アセット未配置時のフォールバック表示
            Text {
                anchors.centerIn: parent
                visible:        !_image._everReady
                text:           "🐱"
                font.pixelSize: Theme.fontMd
            }
        }
    }

    // ── ドロップダウン: CPU使用率の内訳 ────────────────────────
    ColumnLayout {
        width:   parent.width
        spacing: 6

        Text {
            visible:        !RunCatState.ready
            text:           "計測中…"
            font.family:    Theme.fontFamily
            font.pixelSize: Theme.fontXs
            color:          Theme.fgSub
        }

        Repeater {
            model: RunCatState.processes
            delegate: UsageRow {
                required property var modelData
                name:    modelData.name
                detail:  modelData.detail
                count:   modelData.count
                percent: modelData.percent
            }
        }

        // ディスク待ちも猫を速くするので、目立つときは原因として出す
        UsageRow {
            visible: RunCatState.ready && RunCatState.ioWait >= 1
            name:    "I/O 待ち"
            percent: RunCatState.ioWait
        }

        UsageRow {
            visible: RunCatState.ready && RunCatState.other >= 0.1
            name:    "その他"
            percent: RunCatState.other
            dim:     true
        }
    }
}
