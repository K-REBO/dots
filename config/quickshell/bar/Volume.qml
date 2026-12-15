import QtQuick
import QtQuick.Layouts
import ".."
import "../services"
import Quickshell
import Quickshell.Widgets

// ── 音量ウィジェット（pill + dropdown 一体型）───────────────────
//
// Notifications と同じ構造・同じ展開方向。Volume は Bar 中間にあるため、
// pill の右端を固定基準にして dropdown を左へ展開する（右隣の WiFi 等の
// ウィジェットに重ならないようにするため）。Bar.qml の _volSpacer が幅を
// 確保し、PanelWindow がその右端に位置合わせされる。
PanelWindow {
    id: root
    required property var screen

    anchors { top: true; right: true }
    margins {
        top:   Theme.barMargin + (Theme.barHeight - Theme.pillH) / 2
        right: VolumeState.marginRight
    }

    readonly property real _collapsedW: _pillRow.implicitWidth + Theme.paddingMd * 2
    readonly property real _expandedW:  280

    implicitWidth:  _expandedW
    implicitHeight: Theme.pillH + 320
    color:          "transparent"
    exclusionMode:  ExclusionMode.Ignore

    mask: Region {
        x:      _widget.x
        y:      0
        width:  _widget.width
        height: _widget.height
    }

    // _widget.width をそのまま流すと、開閉アニメーションの中間値が毎フレーム
    // Bar.qml 側の _volSpacer.implicitWidth に伝わり、_rightRL.onWidthChanged
    // が連鎖して他の全 spacer(Notifications 含む)の位置再計算を誘発し、
    // Volume を開閉するだけで無関係な Notifications までカクつく原因になって
    // いた。アニメーションの目標値のみを反映し、中間フレームは伝播させない。
    Binding {
        target:   VolumeState
        property: "pillWidth"
        value:    VolumeState.open ? root._expandedW : root._collapsedW
    }

    // ── ウィジェット本体 ──────────────────────────────────────────
    Rectangle {
        id: _widget

        anchors { top: parent.top; right: parent.right }

        width: VolumeState.open ? root._expandedW : root._collapsedW
        Behavior on width {
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
        }

        height: VolumeState.open
                ? (Theme.pillH + 1 + _dropContent.implicitHeight + 16)
                : Theme.pillH
        Behavior on height {
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
        }

        clip:         true
        radius:       Theme.radiusMd
        color:        Theme.bgLight
        border.color: Theme.green
        border.width: VolumeState.open ? 1 : 0
        Behavior on border.width { NumberAnimation { duration: Theme.animFast } }

        HoverHandler {
            onHoveredChanged: VolumeState.open = hovered
        }

        ColumnLayout {
            anchors { top: parent.top; left: parent.left; right: parent.right }
            spacing: 0

            // ── ピル行（常時表示: アイコン + マスター音量%）───────
            Item {
                Layout.fillWidth: true
                implicitHeight:   Theme.pillH

                RowLayout {
                    id: _pillRow
                    // centerIn だとアイコンフォントのグリフ非対称性で見た目が
                    // 左右どちらかに寄って見えるため、左マージン基準で配置し
                    // _collapsedW 側も同じマージンで計算して対称にする。
                    anchors {
                        left:           parent.left
                        leftMargin:     Theme.paddingMd
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: Theme.paddingXs

                    Text {
                        text:           AudioService.icon
                        font.family:    Theme.fontFamily
                        font.pixelSize: Theme.fontMd
                        color:          Theme.green

                        MouseArea {
                            anchors.fill: parent
                            cursorShape:  Qt.PointingHandCursor
                            onClicked:    AudioService.toggleMute()
                            onWheel: (w) => AudioService.changeVolume(w.angleDelta.y > 0 ? 5 : -5)
                        }
                    }

                    Text {
                        text:           AudioService.volume + "%"
                        font.family:    Theme.fontFamily
                        font.pixelSize: Theme.fontSm
                        color:          Theme.green
                    }
                }
            }

            // ── セパレーター ──────────────────────────────────────
            Rectangle {
                Layout.fillWidth: true
                height:           1
                color:            Theme.border
                opacity:          VolumeState.open ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
            }

            // ── ドロップダウン ──────────────────────────────────────
            ColumnLayout {
                id:                 _dropContent
                Layout.fillWidth:   true
                Layout.topMargin:   8
                Layout.leftMargin:  10
                Layout.rightMargin: 10
                spacing:            10
                opacity:            VolumeState.open ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast } }

                // ── システム全体 ─────────────────────────────────
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        text:             "system"
                        font.family:      Theme.fontFamily
                        font.pixelSize:   Theme.fontSm
                        font.bold:        true
                        color:            Theme.fg
                        Layout.fillWidth: true
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.paddingXs

                        // マスタースライダー。bgHover はウィジェット背景 (bgLight) とほぼ同じ暗さで
                        // トラックが見えないため、白ベースの bgPillHov で帯として見せる
                        BarSlider {
                            Layout.fillWidth: true
                            value:      AudioService.volume
                            fillColor:  AudioService.muted ? Theme.fgDim : Theme.green
                            trackColor: Theme.bgPillHov
                            onMoved:    (pct) => AudioService.setVolume(pct)
                            onWheeled:  (d)   => AudioService.changeVolume(d)
                        }

                        // パーセント
                        Text {
                            text:                AudioService.volume + "%"
                            font.family:         Theme.fontFamily
                            font.pixelSize:      Theme.fontXs
                            color:               Theme.fgDim
                            width:               28
                            horizontalAlignment: Text.AlignRight
                        }

                        // ミュートトグル（タップ領域を広めに確保）
                        Item {
                            implicitWidth:  24
                            implicitHeight: 24

                            Text {
                                anchors.centerIn: parent
                                text:           AudioService.muted ? "󰝟" : "󰕿"
                                font.family:    Theme.fontFamily
                                font.pixelSize: Theme.fontSm
                                color:          AudioService.muted ? Theme.fgDim : Theme.fgSub
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape:  Qt.PointingHandCursor
                                onClicked:    AudioService.toggleMute()
                            }
                        }
                    }
                }

                // ── セパレーター ─────────────────────────────────
                Rectangle {
                    Layout.fillWidth: true
                    height:           1
                    color:            Theme.border
                }

                // ── アプリ別音量 ─────────────────────────────────
                Text {
                    text:             "apps"
                    font.family:      Theme.fontFamily
                    font.pixelSize:   Theme.fontSm
                    font.bold:        true
                    color:            Theme.fg
                    Layout.fillWidth: true
                }

                Text {
                    visible:          AudioService.streams.length === 0
                    text:             "再生中のアプリはありません"
                    font.family:      Theme.fontFamily
                    font.pixelSize:   Theme.fontSm
                    color:            Theme.fgSub
                    Layout.fillWidth: true
                }

                Item {
                    Layout.fillWidth:       true
                    Layout.preferredHeight: Math.min(_streamColumn.implicitHeight, 220)
                    visible:                AudioService.streams.length > 0

                    Flickable {
                        id: _streamFlick
                        anchors.fill:   parent
                        contentWidth:   width
                        contentHeight:  _streamColumn.implicitHeight
                        clip:           true
                        boundsBehavior: Flickable.StopAtBounds

                        ColumnLayout {
                            id:      _streamColumn
                            width:   _streamFlick.width
                            spacing: 6

                            Repeater {
                                model: AudioService.streams

                                delegate: RowLayout {
                                    id: _streamRow
                                    required property var modelData

                                    Layout.fillWidth: true
                                    spacing: Theme.paddingXs

                                    // アプリ名
                                    Text {
                                        text:                AudioService.streamName(_streamRow.modelData)
                                        font.family:         Theme.fontFamily
                                        font.pixelSize:      Theme.fontXs
                                        color:               AudioService.streamMuted(_streamRow.modelData) ? Theme.fgDim : Theme.fg
                                        elide:               Text.ElideRight
                                        Layout.fillWidth:    true
                                        Layout.minimumWidth: 30
                                    }

                                    // 個別ミニスライダー
                                    BarSlider {
                                        implicitWidth: 60
                                        value:         AudioService.streamVolume(_streamRow.modelData)
                                        fillColor:     AudioService.streamMuted(_streamRow.modelData) ? Theme.fgDim : Theme.green
                                        trackColor:    Theme.bgPillHov
                                        handleWidth:   8
                                        handleHeight:  10
                                        onMoved:       (pct) => AudioService.setStreamVolume(_streamRow.modelData, pct)
                                        onWheeled:     (d)   => AudioService.setStreamVolume(_streamRow.modelData,
                                                                   AudioService.streamVolume(_streamRow.modelData) + d)
                                    }

                                    // パーセント
                                    Text {
                                        text:                AudioService.streamVolume(_streamRow.modelData) + "%"
                                        font.family:         Theme.fontFamily
                                        font.pixelSize:      Theme.fontXs
                                        color:               Theme.fgDim
                                        width:               26
                                        horizontalAlignment: Text.AlignRight
                                    }

                                    // ミュートトグル（タップ領域を広めに確保）
                                    Item {
                                        implicitWidth:  22
                                        implicitHeight: 22

                                        Text {
                                            anchors.centerIn: parent
                                            text:           AudioService.streamMuted(_streamRow.modelData) ? "󰝟" : "󰕿"
                                            font.family:    Theme.fontFamily
                                            font.pixelSize: Theme.fontXs
                                            color:          AudioService.streamMuted(_streamRow.modelData) ? Theme.fgDim : Theme.fgSub
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape:  Qt.PointingHandCursor
                                            onClicked:    AudioService.toggleStreamMute(_streamRow.modelData)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Item { implicitHeight: 4 }
            }
        }
    }
}
