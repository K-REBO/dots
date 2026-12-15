import QtQuick
import QtQuick.Layouts
import ".."
import "../services"

RowLayout {
    id: root
    spacing: Theme.paddingXs

    property bool hovered: false

    HoverHandler { onHoveredChanged: root.hovered = hovered }

    // ── インライン スライダー（ホバーで展開）──────────────────────
    Item {
        implicitWidth:  root.hovered ? 90 : 0
        implicitHeight: Theme.pillH
        clip: true
        Behavior on implicitWidth {
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
        }

        BarSlider {
            anchors.fill: parent
            value:        BrightnessService.percent
            fillColor:    Theme.yellow
            trackColor:   Theme.bgHover
            inset:        4
            onMoved:      (pct) => BrightnessService.setPercent(pct)
            onWheeled:    (d)   => BrightnessService.change(d)
        }
    }

    // ── アイコン ─────────────────────────────────────────────────
    Text {
        text:           "󰃠"
        font.family:    Theme.fontFamily
        font.pixelSize: Theme.fontMd
        color:          Theme.yellow

        MouseArea {
            anchors.fill: parent
            onWheel: (w) => BrightnessService.change(w.angleDelta.y > 0 ? 5 : -5)
        }
    }

    // ── パーセント ───────────────────────────────────────────────
    Text {
        text:           BrightnessService.percent + "%"
        font.family:    Theme.fontFamily
        font.pixelSize: Theme.fontSm
        color:          Theme.fgDark
    }
}
