import QtQuick
import QtQuick.Layouts
import ".."

// RunCat ドロップダウンの1行（起動元 + % + 内訳 + 使用率バー）
//
// インライン component にすると quickshell のホットリロード時に
// "UsageRow is not a type" で読み込みに失敗するため、別ファイルにしている。
ColumnLayout {
    id: _row
    property string name
    property string detail            // 実際に重い子孫プロセス（例: cc1plus 37%）
    property int    count:   1
    property real   percent: 0
    property bool   dim:     false

    Layout.fillWidth: true
    spacing: 2

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.paddingXs

        Text {
            text:             _row.name
            textFormat:       Text.PlainText
            font.family:      Theme.fontFamily
            font.pixelSize:   Theme.fontXs
            color:            _row.dim ? Theme.fgSub : Theme.fg
            elide:            Text.ElideRight
            Layout.fillWidth: true
        }
        Text {
            visible:        _row.count > 1 && _row.detail === ""
            text:           "×" + _row.count
            font.family:    Theme.fontFamily
            font.pixelSize: Theme.fontXs
            color:          Theme.fgSub
        }
        Text {
            text:                  _row.percent.toFixed(1) + "%"
            font.family:           Theme.fontFamily
            font.pixelSize:        Theme.fontXs
            color:                 _row.dim ? Theme.fgSub : Theme.loadColor(_row.percent)
            horizontalAlignment:   Text.AlignRight
            Layout.preferredWidth: 58
        }
    }

    Text {
        visible:          _row.detail !== ""
        text:             _row.detail
        textFormat:       Text.PlainText
        font.family:      Theme.fontFamily
        font.pixelSize:   Theme.fontXs - 3
        color:            Theme.fgSub
        elide:            Text.ElideRight
        Layout.fillWidth: true
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight:   3
        radius:           1.5
        color:            Theme.bgPill

        Rectangle {
            width:  parent.width * Math.min(1, _row.percent / 100)
            height: parent.height
            radius: parent.radius
            color:  _row.dim ? Theme.fgSub : Theme.loadColor(_row.percent)
        }
    }
}
