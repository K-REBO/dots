pragma Singleton

import QtQuick
import Quickshell.Io
import Quickshell.Services.Pipewire

// PipeWire のネイティブ API で音量を扱う。変化は PipeWire から通知されるので
// ポーリングも wpctl / pactl の起動も不要。
QtObject {
    id: root

    readonly property var _sink:   Pipewire.defaultAudioSink
    readonly property var _source: Pipewire.defaultAudioSource

    // audio プロパティはノードを PwObjectTracker で束縛して初めて使える。
    // 音量を出す対象は動的に増減するため、全ノードを束縛しておく
    property var _tracker: PwObjectTracker { objects: Pipewire.nodes.values }

    // ── スピーカー／マイク ───────────────────────────────────────
    readonly property int  volume:   Math.round((_sink?.audio?.volume ?? 0) * 100)
    readonly property bool muted:    _sink?.audio?.muted ?? false
    readonly property bool micMuted: _source?.audio?.muted ?? false

    readonly property string icon: muted       ? "󰖁"
                                 : volume >= 70 ? "󰕾"
                                 : volume >= 30 ? "󰖀"
                                 :                "󰕿"

    function setVolume(pct) {
        if (_sink?.audio) _sink.audio.volume = Math.max(0, Math.min(100, pct)) / 100
    }
    function changeVolume(delta) { setVolume(volume + delta) }
    function toggleMute()        { if (_sink?.audio) _sink.audio.muted = !_sink.audio.muted }

    // ── ThinkPad マイクミュート LED 同期 ───────────────────────────
    // 状態が変わったとき (と起動時に source が使えるようになったとき) だけ書く
    readonly property bool _micReady: _source?.audio != null
    on_MicReadyChanged:  if (_micReady) _syncLed()
    onMicMutedChanged:   if (_micReady) _syncLed()

    function _syncLed() {
        _led.command = ["bash", "-c",
            "echo $0 > /sys/class/leds/platform::micmute/brightness 2>/dev/null || true",
            micMuted ? "1" : "0"]
        _led.running = true
    }
    property var _led: Process { running: false }

    // ── アプリ別音量 ─────────────────────────────────────────────
    // streams は PwNode の配列。ストリームの出入りがあったときだけ作り直す
    // (値を詰めた配列を毎回作ると、スライダー操作中に Repeater の行が再生成される)。
    // 音量・ミュートは下の stream* 関数で、表示側がノードから直接読む
    property var streams: []
    property string _streamsSig: ""

    readonly property var _streamCandidates:
        Pipewire.nodes.values.filter(n => n.isStream && n.audio != null)

    on_StreamCandidatesChanged: {
        const sig = _streamCandidates.map(n => n.id).join(",")
        if (sig === _streamsSig) return
        _streamsSig = sig
        streams = _streamCandidates
    }

    function streamName(node) {
        return node.properties["application.name"] || node.nickname
            || node.description || node.name
    }
    function streamVolume(node) { return Math.round((node?.audio?.volume ?? 0) * 100) }
    function streamMuted(node)  { return node?.audio?.muted ?? false }

    function setStreamVolume(node, pct) {
        if (node?.audio) node.audio.volume = Math.max(0, Math.min(100, pct)) / 100
    }
    function toggleStreamMute(node) {
        if (node?.audio) node.audio.muted = !node.audio.muted
    }
}
