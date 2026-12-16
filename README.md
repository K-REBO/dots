# dotfiles

NixOS + Home Manager で管理する個人用dotfiles

![demo](assets/demo.gif)

## Stack

- **OS**: NixOS (unstable)
- **WM**: Hyprland（Lua 設定、UWSM で起動）
- **Bar**: Quickshell (QML)
- **Terminal**: Alacritty（Sixel 対応ビルド）
- **Shell**: Zsh + Starship
- **Launcher**: vicinae
- **IME**: Fcitx5 + Hazkey (Zenzai) / Mozc
- **Editor**: Emacs (emacs-pgtk) / VSCode
- **Login / Lock**: ly / hyprlock（どちらもターミナル風）
- **Idle / Wallpaper**: hypridle / awww

## Structure

```
.
├── flake.nix              # Flake entry point
├── home.nix               # Home Manager entry point
├── config/                # Raw config files
│   ├── dictionary/        # 日本語入力のユーザー辞書
│   ├── emacs/             # Emacs init.el
│   ├── fcitx5/            # Fcitx5 settings & 候補ウィンドウのテーマ
│   ├── hazkey/            # Hazkey (日本語入力) settings
│   ├── hypr/              # hyprlock / hypridle, wallpapers & scripts
│   ├── quickshell/        # Quickshell バー (QML)
│   ├── vicinae/           # vicinae launcher config, extensions & scripts
│   └── xremap/            # Key remapping
├── modules/
│   ├── home/              # Home Manager modules
│   │   ├── hyprland.nix       # Hyprland の Lua 設定 (キーバインド等)
│   │   ├── quickshell.nix
│   │   ├── emacs.nix
│   │   ├── zsh.nix
│   │   ├── zsh-completions/   # 手書きzsh補完（_twitter）
│   │   └── ...
│   └── nixos/             # NixOS modules (ThinkPad, Hazkey, captive portal 等)
├── overlays/              # nixpkgs に無い・新しい版が欲しいパッケージ
├── pkgs/                  # 自前でパッケージングしたもの
├── hosts/
│   └── nixos/             # Host-specific config
└── secrets/               # Encrypted secrets (agenix)
```

## Quickshell Bar

独自配色（`config/quickshell/Theme.qml`）の水平トップバー。QML (Quickshell) でスクラッチから自作。
かつては eww を使っていたが Quickshell に全面移行済み。

構成は `config/quickshell/` 配下。`bar/` が表示コンポーネント、`services/` がデータ連携を担う。
音量・バッテリー・Bluetooth は Quickshell の標準モジュール（PipeWire / UPower / BlueZ）の
変化通知で更新し、ポーリングは最小限にしている。

- ドロップダウン付きのウィジェットも含め、すべてバーと**同じ窓**の中で描く。窓は下に長く取り、
  画面の予約はバーの高さだけ、入力はバーの帯と開いているドロップダウンだけで受ける
- pill がそのまま下へ伸びてドロップダウンになる枠は `bar/DropdownPill.qml` が共通で描き、
  各ウィジェットは中身だけを書く
- **software 描画** (`QT_QUICK_BACKEND=software`) で起動する。変わった部分だけを描き直すので、
  常に動く RunCat があっても GPU 描画より軽い

### Bar ウィジェット一覧

左から順に:

| ウィジェット | 説明 |
|---|---|
| **PowerMenu** | NixOSアイコン、ホバーでShutdown/Reboot/Sleep/Lock/Logoutを展開 |
| **Workspaces** | Hyprland IPC をリッスンしてリアルタイム更新。3本指スワイプにハイライトが追従 |
| **Taildrop** | ファイル受信中のみ表示、ファイル名とサイズを表示 |
| **RunCat** | CPU使用率に応じて走る速度が変わる猫。ホバーで原因を起動元コマンド単位（例: `nixos-rebuild` ← `cc1plus`）に表示 |
| **Volume** | ホバーでスライダー展開、スクロールで音量調整、アプリ別音量も操作可 |
| **Network** | SSID表示、ホバーで Wi-Fi の IP と信号強度を展開 |
| **Bluetooth** | クリックで電源のオン/オフ、ホバーで接続中のデバイス名を展開 |
| **Battery** | 電源プロファイル + アイコン + 残量% + 残り時間、ドロップダウンでTLP電源プロファイル切替 |
| **IME** | 英数/日本語の表示とクリックで切替（wayland_fcitx5_indicator が書く状態ファイルを監視） |
| **SleepTime** | 自動ロックまでの時間（5分/15分/30分/1時間/off）を選択。画面オフはその5分後 |
| **Brightness** | ホバーでスライダー展開、スクロールで調整 |
| **Recorder** | 録画中（Shift+Print）のみ表示されるインジケーター |
| **GitHub Issues** | 自分のリポジトリで直近1週間に作られた open な Issue（最大5件）を表示 |
| **Clock** | 日付 + 時刻、クリックでカレンダーポップアップ |
| **Notifications** | 通知ベル（最右）。おやすみモード付き。通知デーモンも Quickshell が兼ねる |

### バー以外のコンポーネント

| | 説明 |
|---|---|
| `bar/Calendar.qml` | 時計から開くカレンダー |
| `bar/FileDropWidget.qml` | 画面上部中央のファイル一時置き場（ドラッグ&ドロップ、Taildrop で送信） |
| `bar/NotificationPopup.qml` | 通知トースト |

## Lock Screen

hyprlock を TTY のログインプロンプト風にしている（`config/hypr/hyprlock.conf`）。
ログイン画面 (ly) と地続きに見える配色で、左上にプロンプト・`Last login`（ロックした時刻）・
fortune、右下に時計、左下にバッテリー/IME/稼働時間/負荷を出す。表示する文字列は
`config/hypr/scripts/lock-info` が組み立てる。

サスペンド前と放置時は hypridle が `loginctl lock-session` でロックし、
ロックし終えるまでサスペンドを待たせる（`inhibit_sleep = 3`）。

## Emacs

`emacs-pgtk` を使用（ネイティブ Wayland 対応 + tree-sitter 統合）。daemon として常駐させ、
メインエディタとして使用するほか、Obsidian の frontend としても活用。

- **パッケージ**: `emacs-pgtk`（pgtk = Pure GTK, Wayland ネイティブ）
- **設定**: `config/emacs/init.el`（rebuild 不要で編集できるよう、リポジトリ内のファイルへのリンク）
- **Nix**: `modules/home/emacs.nix`
- LSP は eglot。tree-sitter grammars は `treesit-grammars.with-all-grammars` で一括管理

## Installation

### 新マシンでのセットアップ

**1. NixOSをインストール後、新マシンのSSHホスト鍵を確認**

```bash
cat /etc/ssh/ssh_host_ed25519_key.pub
```

**2. 現在のマシンで `secrets/secrets.nix` に新マシンの鍵を追加してre-key**

```bash
# secrets/secrets.nix に新マシンのホスト鍵を追加
cd ~/.config/nix/secrets
agenix -r
git add . && git commit -m "add new machine host key" && git push
```

**3. 新マシンでcloneしてrebuild**

```bash
# flakesを有効化（NixOSインストール直後）
export NIX_CONFIG="experimental-features = nix-command flakes"

git clone https://github.com/K-REBO/dots ~/.config/nix
sudo nixos-rebuild switch --flake ~/.config/nix#nixos
```

> WiFiパスワードはagenixで管理しているため、初回rebuildまでは有線か手動でWiFi接続しておく。
> 一部の flake input（chuoprint-cli / CHOIS-cli）は SSH (`git+ssh://`) で取得するため、GitHub に登録した SSH 鍵が必要。

### Standalone Home Manager

```bash
home-manager switch --flake .#bido
```

---

## 災害復旧（マシンが起動不能になった場合）

### 必要なバックアップ

| ファイル | 用途 |
|---|---|
| `~/.ssh/id_ed25519` | **必須** — agenixシークレットの復号に使用 |
| `~/.ssh/github` | GitHub SSH鍵（なければ再生成してGitHubに登録し直すだけ） |

`id_ed25519` さえあれば全シークレットを復号・再暗号化できる。

### 復旧手順

```bash
# 1. 新マシンにSSH鍵を復元
mkdir -p ~/.ssh
cp /backup/id_ed25519 ~/.ssh/
chmod 600 ~/.ssh/id_ed25519

# 2. dotsをclone
export NIX_CONFIG="experimental-features = nix-command flakes"
git clone https://github.com/K-REBO/dots ~/.config/nix

# 3. 新マシンのホスト鍵でシークレットを再暗号化
cat /etc/ssh/ssh_host_ed25519_key.pub  # 新マシンの鍵を確認
# secrets/secrets.nix に追加
cd ~/.config/nix/secrets
agenix -r
git add . && git commit -m "add new machine host key" && git push

# 4. rebuild
sudo nixos-rebuild switch --flake ~/.config/nix#nixos
```

## 自作ツール

flake.nix から直接ビルドして取り込んでいる自作・カスタムツール群。

### 自作リポジトリ

| ツール | リポジトリ | 概要 |
|---|---|---|
| **wayland-fcitx5-indicator** | [K-REBO/wayland_fcitx5_indicator](https://github.com/K-REBO/wayland_fcitx5_indicator) | 入力メソッドを切り替えるとアクティブウィンドウの中央に表示する。fcitx5 のトレイ信号で即座に検知し、状態をバーにも渡す。Home Manager モジュールとして提供 |
| **tp-render** | [K-REBO/tp-render](https://github.com/K-REBO/tp-render) | Obsidian Templater のテンプレートを展開する CLI ツール（Node.js） |
| **discord_bridge** | [K-REBO/discord_bridge](https://github.com/K-REBO/discord_bridge) | Discord に投稿する CLI (`discord_cli`) |
| **chuoprint-cli / CHOIS-cli** | [K-REBO/chuoprint-cli](https://github.com/K-REBO/chuoprint-cli) / [K-REBO/CHOIS-cli](https://github.com/K-REBO/CHOIS-cli) | 大学のプリントポータル (`cpr`) と図書館 OPAC (`chois`) の CLI |

### Fork

| ツール | フォーク元 | 変更点 |
|---|---|---|
| **hyprselect** | [K-REBO/hyprselect](https://github.com/K-REBO/hyprselect) | Hyprland サポートを追加。`Mod+i` でウィンドウにラベルを表示しキー入力でフォーカス。crane (nixpkgs の rustc) でビルド |
| **obsidian-vault-cli** | [K-REBO/obsidian-vault-cli](https://github.com/K-REBO/obsidian-vault-cli) | AI エージェント向け Obsidian LiveSync 対応の暗号化 vault CLI |

### カスタム Nix オーバーレイ

nixpkgs に存在しない、または新しい版が欲しいパッケージを `overlays/` で自前パッケージング。

| パッケージ | ソース | 手法 |
|---|---|---|
| **Apple Color Emoji** | GitHub Release (TTF) | `stdenvNoCC.mkDerivation` でフォントをインストール |
| **twitter-cli** | GitHub (未リリースの修正入りコミット) | `buildPythonApplication` + 非標準依存 `xclienttransaction` を手動ビルド |
| **gh-grass** | [koki-develop/gh-grass](https://github.com/koki-develop/gh-grass) | `buildGoModule` でソースからビルド。ターミナルに GitHub contribution グラフを表示 |
| **yt-dlp** | master (flake input) | 対象サイトの仕様変更に追従するため、リリース版ではなく master を使う |
| **alacritty** | nixpkgs | `withGraphics = true` で Sixel 対応にする |
| **hyprselect / tp-render / chois / cpr** | 各 flake input | crane / `buildGoModule` 等でビルド |

## Flake Inputs

- [nixpkgs](https://github.com/nixos/nixpkgs) (unstable)
- [home-manager](https://github.com/nix-community/home-manager)
- [agenix](https://github.com/ryantm/agenix) - Secret management
- [crane](https://github.com/ipetkov/crane) - Rust builds
- [nix-index-database](https://github.com/Mic92/nix-index-database) - プリビルド済み nix-index DB
- [deploy-rs](https://github.com/serokell/deploy-rs) - Deployment
- [nix-hazkey](https://github.com/aster-void/nix-hazkey) - Hazkey (Zenzai) の NixOS モジュール
- [bootvine](https://codeberg.org/wvhulle/bootvine) - 起動/シャットダウン時に systemd ジョブをツリー表示
- [weathr](https://github.com/Veirt/weathr) - 天気予報 CLI
- [wayluse](https://github.com/nakasyou/wayluse) - Wayland 向け Computer Use（必要なときだけ手動で起動）
- [rex](https://pkgs.superlogical.com/rex/nix/stable.tar.gz) - ターミナルマルチプレクサ
- ほか自作ツール・オーバーレイ用のソース（上記）
