import QtQuick
import ".."

// ── pill + ドロップダウン一体型ウィジェットの枠 ─────────────────────
//
// バーの中に置き、マウスを乗せると pill がそのまま下へ伸びてドロップダウンになる。
// 枠 (幅・高さのアニメーション、角丸、枠線、区切り線) はここで描き、
// 各ウィジェットは中身だけを書く:
//
//   DropdownPill {
//       open: MyState.open
//       onHoverChanged: (hovered) => MyState.open = hovered
//       collapsedWidth: 40; expandedWidth: 300
//       borderColor: Theme.cyan
//       pill: Item { anchors.fill: parent; ... }          // pill の中身 (高さ pillH)
//       ColumnLayout { width: parent.width; ... }          // ドロップダウンの中身 (1 つ)
//   }
//
// 部品自体の幅 (implicitWidth) は開閉アニメーション中の幅に合わせるので、
// バーの隣の pill も同じフレームで動く。
Item {
    id: root

    required property bool open

    // "right": pill の右端を基準に左へ広がる (collapsedWidth ⇔ expandedWidth)
    // "left":  pill の左端を基準にし、幅は fixedWidth のまま下へだけ伸びる
    property string align:          "right"
    property real   collapsedWidth: 0
    property real   expandedWidth:  0
    property real   fixedWidth:     0

    property color  borderColor: Theme.cyan
    property real   borderWidth: open ? 1 : 0
    property real   radius:      Theme.radiusMd

    // ドロップダウンの中身の左右の余白。dropWidth を指定すると中身の幅を固定し、
    // 右端にそろえる (開閉中に文字が折り返して見えるのを防ぐ)
    property real dropMargin: 10
    property real dropWidth:  0

    property alias pill:         _pill.data
    default property alias drop: _drop.data

    // 表示部分 (pill + ドロップダウン)。Bar.qml がバーの入力マスクに加える
    property alias widget: _widget

    signal hoverChanged(bool hovered)

    implicitWidth:  align === "left" ? _widget.implicitWidth : _widget.width
    implicitHeight: Theme.pillH

    readonly property real _dropHeight: _drop.children.length > 0 ? _drop.children[0].implicitHeight : 0

    Rectangle {
        id: _widget

        anchors.top:   parent.top
        anchors.left:  root.align === "left" ? parent.left : undefined
        anchors.right: root.align === "left" ? undefined : parent.right

        implicitWidth: root.fixedWidth
        width: root.align === "left" ? implicitWidth
             : (root.open ? root.expandedWidth : root.collapsedWidth)
        Behavior on width {
            enabled: root.align !== "left"
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
        }

        // pill + 区切り線 (1px) + 上下の余白 (8px ずつ) + 中身
        height: root.open ? Theme.pillH + 1 + root._dropHeight + 16 : Theme.pillH
        Behavior on height {
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
        }

        clip:         true
        radius:       root.radius
        color:        Theme.bgLight
        border.color: root.borderColor
        border.width: root.borderWidth
        Behavior on border.color { ColorAnimation  { duration: Theme.animNormal } }
        Behavior on border.width { NumberAnimation { duration: Theme.animFast } }

        HoverHandler {
            onHoveredChanged: root.hoverChanged(hovered)
        }

        // ── pill ──────────────────────────────────────────────────
        Item {
            id: _pill
            width:  parent.width
            height: Theme.pillH
        }

        // ── 区切り線 ──────────────────────────────────────────────
        Rectangle {
            y:       Theme.pillH
            width:   parent.width
            height:  1
            color:   Theme.border
            opacity: root.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
        }

        // ── ドロップダウン ────────────────────────────────────────
        Item {
            id: _drop
            y:      Theme.pillH + 1 + 8
            x:      root.dropWidth > 0 ? parent.width - root.dropMargin - root.dropWidth : root.dropMargin
            width:  root.dropWidth > 0 ? root.dropWidth : parent.width - root.dropMargin * 2
            height: root._dropHeight
            opacity: root.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
        }
    }
}
