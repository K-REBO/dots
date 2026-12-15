import QtQuick
import ".."

// ドロップダウン付きウィジェット (独立した PanelWindow) の場所取り。
//
// バーの RowLayout に pill の幅だけ確保し、自分の画面上の位置を
// target の marginLeft (align: "left") か marginRight (align: "right") に書き込む。
// PanelWindow 側はその値で自分を配置するので、pill がバーの中に並んで見える。
//   right: pill の右端を基準に、ドロップダウンが左へ広がるウィジェット向け
//   left:  pill の左端を基準にするウィジェット向け
Item {
    id: root

    required property QtObject target   // pillWidth と marginLeft / marginRight を持つ State
    required property var barScreen
    property string align: "right"

    implicitWidth:  target.pillWidth
    implicitHeight: Theme.pillH

    function sync() {
        if (align === "left")
            target.marginLeft = Theme.barMargin + mapToItem(null, 0, 0).x
        else
            target.marginRight = barScreen.width - Theme.barMargin - mapToItem(null, width, 0).x
    }

    onXChanged:            Qt.callLater(sync)
    onWidthChanged:        Qt.callLater(sync)
    Component.onCompleted: Qt.callLater(sync)
}
