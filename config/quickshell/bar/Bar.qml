import QtQuick
import QtQuick.Layouts
import ".."
import "../services"
import Quickshell

// ── フローティングバー ─────────────────────────────────────────────
PanelWindow {
    id: root

    required property var screen

    anchors { top: true; left: true; right: true }
    margins { top: Theme.barMargin; left: Theme.barMargin; right: Theme.barMargin }

    // ドロップダウン付きのウィジェットもこの窓の中で描くので、窓は下に長くとる。
    // 画面の予約はバーの高さだけにし、入力はバーの帯と各ウィジェットだけで受ける
    readonly property real _dropdownMax: 420

    implicitHeight: Theme.barHeight + _dropdownMax
    color:          "transparent"
    exclusionMode:  ExclusionMode.Normal
    exclusiveZone:  Theme.barHeight

    mask: Region {
        x: 0; y: 0
        width:  root.width
        height: Theme.barHeight

        Region { item: _cat.widget }
        Region { item: _vol.widget }
        Region { item: _bat.widget }
        Region { item: _sleep.widget }
        Region { item: _gh.widget }
        Region { item: _notif.widget }
    }


    RowLayout {
        anchors {
            top:          parent.top
            left:         parent.left
            right:        parent.right
            leftMargin:   14
            rightMargin:  14
            topMargin:    4
        }
        height: Theme.barHeight - 8
        spacing: Theme.gap

        // ── 左: パワーメニュー ─────────────────────────────────────
        Rectangle {
            implicitHeight: Theme.pillH
            implicitWidth:  _pm.implicitWidth + 20
            radius:         Theme.radiusMd
            color:          _pmHov.hovered ? Theme.bgHover : Theme.bgLight
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            HoverHandler {
                id: _pmHov
                onHoveredChanged: _pm.expanded = hovered
            }

            PowerMenu {
                id:               _pm
                anchors.centerIn: parent
            }
        }

        Item { implicitWidth: 4 }

        // ── ワークスペース ─────────────────────────────────────────
        Rectangle {
            implicitHeight: Theme.pillH
            implicitWidth:  _ws.implicitWidth + 20
            radius:         Theme.radiusMd
            color:          Theme.bgLight

            Workspaces {
                id:              _ws
                anchors.centerIn: parent
                barScreen:       root.screen
            }
        }

        Item { implicitWidth: 4 }

        // ── 中央スペーサー ────────────────────────────────────────
        Item { Layout.fillWidth: true }

        // ── 右: ウィジェット群 ─────────────────────────────────────
        RowLayout {
            id:      _rightRL
            spacing: Theme.gap


            // Taildrop
            Rectangle {
                implicitHeight: Theme.pillH
                implicitWidth:  _tdrop.implicitWidth + 20
                radius:         Theme.radiusWs
                color:          Theme.bgLight
                visible:        _tdrop.active

                Taildrop {
                    id:               _tdrop
                    anchors.centerIn: parent
                }
            }

            // RunCat
            RunCat {
                id: _cat
            }

            // 音量
            Volume {
                id: _vol
            }

            // WiFi
            Rectangle {
                implicitHeight: Theme.pillH
                implicitWidth:  _net.implicitWidth + 20
                radius:         Theme.radiusWs
                color:          Theme.bgLight

                Network {
                    id:              _net
                    anchors.centerIn: parent
                }
            }

            // Bluetooth
            Rectangle {
                implicitHeight: Theme.pillH
                implicitWidth:  _bt.implicitWidth + 20
                radius:         Theme.radiusWs
                color:          Theme.bgLight

                Bluetooth {
                    id:              _bt
                    anchors.centerIn: parent
                }
            }

            // バッテリー
            Battery {
                id: _bat
            }

            // IME（自己完結コンポーネント）
            Ime {}

            // スリープタイム
            SleepTime {
                id: _sleep
            }

            // 輝度
            Rectangle {
                implicitHeight: Theme.pillH
                implicitWidth:  _bri.implicitWidth + 20
                radius:         Theme.radiusWs
                color:          Theme.bgLight

                Brightness {
                    id:              _bri
                    anchors.centerIn: parent
                }
            }

            // Recorder
            Rectangle {
                implicitHeight: Theme.pillH
                implicitWidth:  _rec.implicitWidth + 20
                radius:         Theme.radiusWs
                color:          Theme.bgLight
                visible:        _rec.recording

                Recorder {
                    id:               _rec
                    anchors.centerIn: parent
                }
            }

            // GitHub Issues
            GithubIssues {
                id: _gh
            }


            // 日時
            Rectangle {
                implicitHeight: Theme.pillH
                implicitWidth:  _clk.implicitWidth + 28
                radius:         Theme.radiusMd
                color:          Theme.bgLight
                border.color:   Theme.cyan
                border.width:   CalendarState.open ? 1 : 0
                Behavior on border.width { NumberAnimation { duration: Theme.animFast } }
                Binding { target: CalendarState; property: "clockPillWidth"; value: implicitWidth }

                Clock {
                    id:               _clk
                    anchors.centerIn: parent
                }
            }

            // 通知ベル（最右）
            Notifications {
                id: _notif
            }
        }
    }
}
