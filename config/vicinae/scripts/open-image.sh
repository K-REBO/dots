#!/usr/bin/env bash
# @vicinae.schemaVersion 1
# @vicinae.title 画像を開く (feh)
# @vicinae.description ホーム直下と downloads の画像を新しい順に選んで feh で開く
# @vicinae.keywords ["feh", "image", "gazou", "screenshot"]
# @vicinae.mode silent

# silentモードはスクリプト終了を待つため、選択からfehの起動までを切り離して実行する
if [[ ${1:-} != --pick ]]; then
  setsid -f "$0" --pick >/dev/null 2>&1 </dev/null
  exit 0
fi

# ウィンドウを閉じてもdmenuプロセスは残ることがあるため、前回の分を片付ける
pkill -f '^vicinae dmenu --navigation-title 画像を開く'

images=(-type f ! -path '*/.*' '(' -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' ')' -printf '%T@\t%p\n')

selected=$(
  {
    find "$HOME" -maxdepth 1 "${images[@]}"
    find "$HOME/downloads" "${images[@]}"
  } | sort -rn | head -n 500 | cut -f2- |
    vicinae dmenu --navigation-title "画像を開く" --placeholder "画像を検索"
)

[[ -n $selected ]] && exec feh --scale-down --auto-zoom -- "$selected"
