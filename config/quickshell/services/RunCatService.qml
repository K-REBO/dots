pragma Singleton

import QtQuick

QtObject {
    id: root

    // ── アニメーションフレーム数(assets/runcat/ のフレーム枚数に合わせる) ──
    readonly property int frameCount: 26

    property int frameIndex: 0

    // ── 速度マッピング(ms) ───────────────────────────────────────
    // 猫のコマごとにバーの窓全体を描き直すので、待機中は控えめにする。
    // 最速は画面の更新 (約 60Hz) より速くしても描かれないので 16ms で止める
    readonly property int _minInterval: 16   // 負荷最大時(最速で走る)
    readonly property int _maxInterval: 90   // アイドル時(最遅、約 11fps)

    // 速度ソース(0.0-1.0)。将来 memory/network 等に切り替え可能にする想定。
    readonly property real activity: SystemStatsService.cpuPercent / 100

    readonly property int frameInterval:
        Math.round(_maxInterval - activity * (_maxInterval - _minInterval))

    property var _timer: Timer {
        interval: root.frameInterval
        running:  true
        repeat:   true
        onTriggered: root.frameIndex = (root.frameIndex + 1) % root.frameCount
    }
}
