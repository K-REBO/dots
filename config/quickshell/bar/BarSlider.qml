import QtQuick
import ".."

// 横長のスライダー (輝度・音量・アプリ別音量)。値は 0〜100。
// 値そのものは持たず、操作は moved / wheeled で呼び出し元に渡す
// (実際の値はサービスから戻ってくる value で表示する)
Item {
    id: root

    property real  value:        0
    property color fillColor:    Theme.green
    property color trackColor:   Theme.bgPillHov
    property real  inset:        2      // 左右の余白 (つまみが端からはみ出さないように)
    property real  trackHeight:  6
    property real  handleWidth:  10
    property real  handleHeight: 12

    signal moved(int percent)   // クリック・ドラッグした位置の値
    signal wheeled(int delta)   // ホイール 1 段で ±5

    implicitHeight: 20

    readonly property real _fillWidth: Math.max(0, value / 100 * _track.width)

    Rectangle {
        id: _track
        anchors.verticalCenter: parent.verticalCenter
        x:      root.inset
        width:  parent.width - root.inset * 2
        height: root.trackHeight
        radius: root.trackHeight / 2
        color:  root.trackColor

        Rectangle {
            width:  root._fillWidth
            height: root.trackHeight
            radius: root.trackHeight / 2
            color:  root.fillColor
            Behavior on width { NumberAnimation { duration: 60 } }
        }

        // つまみ (ホバー・ドラッグ中だけ表示)
        Rectangle {
            x:       root._fillWidth - root.handleWidth / 2
            y:       (root.trackHeight - root.handleHeight) / 2
            width:   root.handleWidth
            height:  root.handleHeight
            radius:  3
            color:   Theme.fg
            visible: _area.containsMouse || _area.pressed
        }
    }

    MouseArea {
        id: _area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape:  Qt.SizeHorCursor

        function apply(mx) {
            root.moved(Math.round(Math.max(0, Math.min(100,
                (mx - root.inset) / Math.max(1, width - root.inset * 2) * 100))))
        }
        onPressed:         (m) => apply(m.x)
        onPositionChanged: (m) => { if (pressed) apply(m.x) }
        onWheel:           (w) => root.wheeled(w.angleDelta.y > 0 ? 5 : -5)
    }
}
