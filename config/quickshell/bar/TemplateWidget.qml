import QtQuick
import QtQuick.Layouts
import ".."
import "../services"

// ═══════════════════════════════════════════════════════════════════
// TemplateWidget — pill + dropdown 一体型ウィジェットのテンプレート
// ※ このファイルは現在バーから外れています。新ウィジェットの雛形として使用してください。
//
// 使い方:
//   1. TemplateWidget.qml → MyWidget.qml にコピー
//   2. TemplateState.qml  → MyWidgetState.qml にコピー（TemplateState → MyWidgetState に置換）
//   3. services/qmldir に `singleton MyWidgetState 1.0 MyWidgetState.qml` を追加
//   4. bar/qmldir に `MyWidget 1.0 MyWidget.qml` を追加
//   5. Bar.qml の RowLayout に `MyWidget { id: _my }` を置き、
//      root の mask に `Region { item: _my.widget }` を加える
//
// 構造:
//   枠 (pill からドロップダウンまでの幅・高さのアニメーション、枠線、区切り線) は
//   DropdownPill が描く。ここでは pill の中身 (pill:) とドロップダウンの中身
//   (ColumnLayout 1 つ) だけを書く。
DropdownPill {
    id: root

    open:           TemplateState.open
    onHoverChanged: (hovered) => TemplateState.open = hovered
    collapsedWidth: Theme.fontMd + 20  // icon + 水平 padding
    expandedWidth:  240
    borderColor:    Theme.cyan
    dropMargin:     12

    // ── ピル行 ────────────────────────────────────────────
    pill: Item {
        anchors.fill: parent

        RowLayout {
            anchors.centerIn: parent
            spacing:          Theme.paddingXs

            // 横展開エリア（Volume のスライダー位置相当）
            Item {
                implicitWidth:  TemplateState.open ? _pillContent.implicitWidth : 0
                implicitHeight: Theme.pillH
                clip: true
                Behavior on implicitWidth {
                    NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
                }

                // ── ここに横展開コンテンツを実装 ─────────
                RowLayout {
                    id:      _pillContent
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.paddingXs

                    Text {
                        text:           "テンプレート"
                        font.family:    Theme.fontFamily
                        font.pixelSize: Theme.fontSm
                        color:          Theme.fg
                        opacity:        TemplateState.open ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
                    }
                }
            }

            // アイコン
            Text {
                text:           ""
                font.family:    Theme.fontFamily
                font.pixelSize: Theme.fontMd
                color:          TemplateState.open ? Theme.cyan : Theme.fg
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
            }
        }
    }

    // ── ドロップダウンコンテンツ ──────────────────────────
    ColumnLayout {
        id:    _dropContent
        width: parent.width
        spacing:            6

        // ── ここにドロップダウンアイテムを実装 ───────────
        Repeater {
            model: [
                { icon: "", label: "アイテム 1" },
                { icon: "", label: "アイテム 2" },
                { icon: "", label: "アイテム 3" },
            ]

            delegate: Rectangle {
                Layout.fillWidth: true
                implicitHeight:   32
                radius:           Theme.radiusSm
                color:            _rowHov.hovered ? Theme.bgHover : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                HoverHandler { id: _rowHov }

                MouseArea {
                    anchors.fill: parent
                    cursorShape:  Qt.PointingHandCursor
                    onClicked:    TemplateState.open = false
                }

                RowLayout {
                    anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                    spacing: 8

                    Text {
                        text:           modelData.icon
                        font.family:    Theme.fontFamily
                        font.pixelSize: Theme.fontSm
                        color:          Theme.cyan
                    }
                    Text {
                        text:             modelData.label
                        font.family:      Theme.fontFamily
                        font.pixelSize:   Theme.fontSm
                        color:            Theme.fg
                        Layout.fillWidth: true
                    }
                }
            }
        }

        Item { implicitHeight: 4 }
    }
}
