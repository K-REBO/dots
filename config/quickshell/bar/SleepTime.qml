import QtQuick
import QtQuick.Layouts
import ".."
import "../services"

// ── SleepTime ウィジェット（pill + dropdown 一体型）──────────────────
//
// バーの中に置く部品。pill の左上を基準に、ホバーで下へ展開する。
DropdownPill {
    id: root

    open:           SleepTimeState.open
    onHoverChanged: (hovered) => SleepTimeState.open = hovered
    align:          "left"
    fixedWidth:     _pillRow.implicitWidth + 20
    borderColor:    Theme.yellow

    // ── ピル行 ────────────────────────────────────────────
    pill: Item {
        anchors.fill: parent

        RowLayout {
            id:      _pillRow
            anchors.centerIn: parent
            spacing: Theme.paddingSm

            Text {
                text:           "󰒲"
                font.family:    Theme.iconFontFamily
                font.pixelSize: Theme.fontSm
                color:          SleepTimeState.open ? Theme.yellow : Theme.fgDark
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
            }

            Text {
                text:           SleepTimeService.label
                font.family:    Theme.fontFamily
                font.pixelSize: Theme.fontSm
                color:          Theme.yellow
            }
        }
    }

    // ── ドロップダウンコンテンツ ──────────────────────────
    ColumnLayout {
        id:    _dropContent
        width: parent.width
        spacing:            4

        Repeater {
            model: [
                { label: "5m",   seconds: 300  },
                { label: "15m",  seconds: 900  },
                { label: "30m",  seconds: 1800 },
                { label: "1h", seconds: 3600 },
                { label: "off",  seconds: 0    },
            ]

            delegate: Rectangle {
                required property var modelData

                readonly property bool isCurrent:
                    SleepTimeService.seconds === modelData.seconds

                Layout.fillWidth: true
                implicitHeight:   28
                radius:           Theme.radiusSm
                color: {
                    if (_hov.hovered) return Qt.rgba(
                        Theme.yellow.r, Theme.yellow.g, Theme.yellow.b, 0.18)
                    if (isCurrent)    return Qt.rgba(
                        Theme.yellow.r, Theme.yellow.g, Theme.yellow.b, 0.12)
                    return "transparent"
                }
                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                border.color: isCurrent
                    ? Qt.rgba(Theme.yellow.r, Theme.yellow.g, Theme.yellow.b, 0.5)
                    : "transparent"
                border.width: 1

                HoverHandler { id: _hov }
                MouseArea {
                    anchors.fill: parent
                    cursorShape:  Qt.PointingHandCursor
                    onClicked: {
                        SleepTimeService.set(modelData.seconds)
                        SleepTimeState.open = false
                    }
                }

                Text {
                    anchors.centerIn:   parent
                    text:               modelData.label
                    font.family:        Theme.fontFamily
                    font.pixelSize:     Theme.fontSm
                    font.bold:          isCurrent
                    color:              isCurrent ? Theme.yellow : Theme.fgDark
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                }
            }
        }

        Item { implicitHeight: 4 }
    }
}
