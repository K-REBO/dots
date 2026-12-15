pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// IME の状態 ("A" = 英数, "あ" = 日本語)。
// wayland_fcitx5_indicator が fcitx5 のトレイ信号 (NewIcon) で切り替えを即座に検知し、
// 現在の入力メソッド名を $XDG_RUNTIME_DIR/fcitx5-im に書くので、その変化を監視する。
// インジケーターが動いていない (ファイルが無い) 間だけ、fcitx5-remote を 2 秒ごとに読む
QtObject {
    id: root

    property string mode: "A"
    property string icon: "A"

    function _set(m) { mode = m; icon = m }

    // ── インジケーターの状態ファイル ─────────────────────────────
    property bool _fromFile: false

    property var _state: FileView {
        path:          Quickshell.env("XDG_RUNTIME_DIR") + "/fcitx5-im"
        watchChanges:  true
        // インジケーターが動いていない間はファイルが無いのが正常 (フォールバック中に
        // 2 秒ごとの読み直しで警告がログを埋めないようにする)
        printErrors:   false
        onFileChanged: reload()
        onLoaded: {
            const im = text().trim()
            if (!im) return          // 書き込み途中の空読みは無視する
            root._fromFile = true
            root._set(im.startsWith("keyboard") ? "A" : "あ")
        }
        onLoadFailed: root._fromFile = false
    }

    // ── フォールバック: fcitx5-remote (1 = 英数, 2 = 日本語) ──────────
    property var _proc: Process {
        command: ["fcitx5-remote"]
        running: false
        stdout: SplitParser {
            onRead: line => root._set(parseInt(line.trim()) === 2 ? "あ" : "A")
        }
    }

    function refresh() {
        if (_fromFile) return
        _proc.running = true
        _state.reload()             // インジケーターが起動していればファイル監視に戻る
    }

    property var _timer: Timer {
        interval: 2000; repeat: true
        running:  !root._fromFile
        onTriggered: root.refresh()
    }

    function toggle() { _toggle.running = true }

    property var _toggle: Process {
        command: ["fcitx5-remote", "-t"]
        running: false
        onExited: root.refresh()     // ファイル監視中はインジケーター経由で更新される
    }

    Component.onCompleted: refresh()
}
