import QtQuick
import QtQuick.Layouts
import ".."
import "../services"
import Quickshell
import Quickshell.Widgets

// ── 音量ウィジェット（pill + dropdown 一体型）───────────────────
//
// バーの中に置く部品。pill の右端を基準に dropdown を左へ展開する
// (右隣の WiFi 等のウィジェットに重ならないようにするため)。
DropdownPill {
    id: root

    open:           VolumeState.open
    onHoverChanged: (hovered) => VolumeState.open = hovered
    collapsedWidth: _pillRow.implicitWidth + Theme.paddingMd * 2
    expandedWidth:  280
    borderColor:    Theme.green

    // ── ピル行 ────────────────────────────────────────────
    pill: Item {
        anchors.fill: parent

        RowLayout {
            id: _pillRow
            // centerIn だとアイコンフォントのグリフ非対称性で見た目が
            // 左右どちらかに寄って見えるため、左マージン基準で配置し
            // collapsedWidth 側も同じマージンで計算して対称にする。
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

    // ── ドロップダウンコンテンツ ──────────────────────────
    ColumnLayout {
        id:    _dropContent
        width: parent.width
        spacing:            10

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
