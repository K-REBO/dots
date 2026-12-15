#!/usr/bin/env bash
# 録画保存先
SAVE_DIR="$HOME/downloads"
mkdir -p "$SAVE_DIR"
# quickshell (bar/Recorder.qml) が監視する状態ファイル。録画中だけ開始時刻が入る
STATE="$XDG_RUNTIME_DIR/wf-recorder.start"

if pgrep -x "wf-recorder" > /dev/null; then
    # 停止
    pkill --signal SIGINT wf-recorder
else
    # 開始（タイムスタンプ付きファイル名）
    FILENAME="$SAVE_DIR/recording_$(date +%Y%m%d_%H%M%S).mp4"
    date +%s > "$STATE"
    # 停止でも異常終了でも、wf-recorder が終わったら状態を空にする
    {
        wf-recorder --audio=alsa_output.pci-0000_04_00.6.HiFi__Speaker__sink.monitor -f "$FILENAME"
        : > "$STATE"
    } &
fi
