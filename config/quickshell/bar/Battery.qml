import QtQuick
import QtQuick.Layouts
import ".."
import "../services"

// ── Battery ウィジェット（pill + dropdown 一体型）─────────────────────
//
// バーの中に置く部品。pill の左上を基準に、ホバーで下へ展開する。
DropdownPill {
    id: root

    open:           BatteryState.open
    onHoverChanged: (hovered) => BatteryState.open = hovered
    align:          "left"
    // pillRow（時刻表示の有無で幅が変わる）と dropdown 内容の広い方に合わせ、dropdown の崩れを防ぐ
    fixedWidth:     Math.max(_pillRow.implicitWidth, _dropContent.implicitWidth) + 20
    // AC 接続中は赤の 2px、それ以外は開いたときだけ青の 1px
    borderColor:    BatteryService.acOnline ? Theme.red : Theme.blue
    borderWidth:    BatteryService.acOnline ? 2 : (open ? 1 : 0)

    // ── ピル行 ────────────────────────────────────────────
    pill: Item {
        anchors.fill: parent

        RowLayout {
            id:      _pillRow
            anchors.centerIn: parent
            spacing: Theme.paddingSm

            Text {
                text: {
                    switch (TlpService.currentProfile) {
                        case "performance": return "󱐋"
                        case "balanced":    return "󰾆"
                        case "low-power":   return "󰌱"
                        default:            return "󰾆"
                    }
                }
                font.family:    Theme.fontFamily
                font.pixelSize: Theme.fontSm
                color: {
                    switch (TlpService.currentProfile) {
                        case "performance": return Theme.orange
                        case "balanced":    return Theme.yellow
                        case "low-power":   return Theme.green
                        default:            return Theme.fgDim
                    }
                }
                Behavior on color { ColorAnimation { duration: Theme.animNormal } }
            }

            Text {
                text:           BatteryService.icon
                font.family:    Theme.fontFamily
                font.pixelSize: Theme.fontMd
                color: {
                    if (BatteryService.status === "Charging") return Theme.green
                    if (BatteryService.percent <= 15)         return Theme.red
                    if (BatteryService.percent <= 35)         return Theme.yellow
                    return Theme.blue
                }
                Behavior on color { ColorAnimation { duration: 500 } }
            }

            Text {
                text:           BatteryService.percent + "%"
                font.family:    Theme.fontFamily
                font.pixelSize: Theme.fontSm
                color: {
                    if (BatteryService.status === "Charging") return Theme.green
                    if (BatteryService.percent <= 15)         return Theme.red
                    if (BatteryService.percent <= 35)         return Theme.yellow
                    return Theme.blue
                }
                Behavior on color { ColorAnimation { duration: 500 } }
            }

            Text {
                visible:        BatteryService.timeLeft !== ""
                text:           BatteryService.timeLeft
                font.family:    Theme.fontFamily
                font.pixelSize: Theme.fontSm - 1
                color:          Theme.purple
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
                { icon: "󱐋", label: "Perf", profile: "performance", accent: Theme.orange },
                { icon: "󰾆", label: "Bal",  profile: "balanced",    accent: Theme.yellow },
                { icon: "󰌱", label: "Low",  profile: "low-power",   accent: Theme.green  },
            ]

            delegate: Rectangle {
                required property var modelData

                readonly property bool  isCurrent: TlpService.currentProfile === modelData.profile
                readonly property color accent:    modelData.accent

                Layout.fillWidth: true
                implicitWidth:    _rowContent.implicitWidth + 20
                implicitHeight:   28
                radius:           Theme.radiusSm
                color: {
                    if (_hov.hovered) return Qt.rgba(accent.r, accent.g, accent.b, 0.18)
                    if (isCurrent)    return Qt.rgba(accent.r, accent.g, accent.b, 0.12)
                    return "transparent"
                }
                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                border.color: isCurrent
                    ? Qt.rgba(accent.r, accent.g, accent.b, 0.5)
                    : "transparent"
                border.width: 1

                HoverHandler { id: _hov }
                MouseArea {
                    anchors.fill: parent
                    cursorShape:  Qt.PointingHandCursor
                    onClicked: {
                        TlpService.setProfile(modelData.profile)
                        BatteryState.open = false
                    }
                }

                RowLayout {
                    id: _rowContent
                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                    spacing: 6

                    Text {
                        text:           modelData.icon
                        font.family:    Theme.fontFamily
                        font.pixelSize: Theme.fontSm
                        color:          isCurrent ? accent : Theme.fgDark
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    }
                    Text {
                        text:             modelData.label
                        font.family:      Theme.fontFamily
                        font.pixelSize:   Theme.fontSm
                        font.bold:        isCurrent
                        color:            isCurrent ? accent : Theme.fgDark
                        Layout.fillWidth: true
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    }
                }
            }
        }

        Item { implicitHeight: 4 }
    }
}
