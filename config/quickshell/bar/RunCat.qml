import QtQuick
import QtQuick.Layouts
import ".."
import "../services"
import Quickshell

// ── RunCat ウィジェット（pill + dropdown 一体型）──────────────────────
//
// CPU負荷に応じて走る速度が変わる猫。ホバーすると下に展開し、何がCPUを
// 使っているかを起動元のコマンド単位で表示する。pill の右端を基準に左へ広がる。
// 猫は右端に固定し、展開してもカーソル下から動かさない。
Item {
    id: root

    // 表示部分 (pill + ドロップダウン)。Bar.qml がバーの入力マスクに加える
    property alias widget: _widget

    readonly property real _spriteSize: Theme.pillH - 8
    readonly property real _collapsedW: _spriteSize + 20
    readonly property real _expandedW:  320

    // pill の場所は開閉アニメーション中の幅に合わせる。バーと同じ窓なので、
    // 隣の pill も同じフレームで動く (別窓だった頃は位置の受け渡しが遅れていた)
    implicitWidth:  _widget.width
    implicitHeight: Theme.pillH

    // ── ウィジェット本体 ──────────────────────────────────────────
    Rectangle {
        id: _widget

        anchors { top: parent.top; right: parent.right }

        width: RunCatState.open ? root._expandedW : root._collapsedW
        Behavior on width {
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
        }

        height: RunCatState.open
                ? (Theme.pillH + 1 + _dropContent.implicitHeight + 16)
                : Theme.pillH
        Behavior on height {
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
        }

        clip:   true
        radius: Theme.radiusWs
        color:  Theme.bgLight

        // CPU使用率に応じた枠線（50%以上で黄色、80%以上で赤）
        border.width: SystemStatsService.cpuPercent >= 50 ? 2 : (RunCatState.open ? 1 : 0)
        border.color: Theme.loadColor(SystemStatsService.cpuPercent)
        Behavior on border.color { ColorAnimation { duration: Theme.animNormal } }
        Behavior on border.width { NumberAnimation { duration: Theme.animFast } }

        HoverHandler {
            onHoveredChanged: RunCatState.open = hovered
        }

        // ── ピル行: 猫（右端固定）+ 展開時のみCPU使用率 ────────────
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

        // ── セパレーター ──────────────────────────────────────────
        Rectangle {
            y:       Theme.pillH
            width:   parent.width
            height:  1
            color:   Theme.border
            opacity: RunCatState.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
        }

        // ── ドロップダウン: CPU使用率の内訳 ────────────────────────
        // 幅は展開後の値で固定し、開閉中に文字が詰まって見えるのを防ぐ
        ColumnLayout {
            id: _dropContent
            anchors { right: parent.right; rightMargin: Theme.paddingMd }
            y:       Theme.pillH + 1 + 8
            width:   root._expandedW - Theme.paddingMd * 2
            spacing: 6
            opacity: RunCatState.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.animFast } }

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
}
