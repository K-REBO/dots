{ config, pkgs, inputs, ... }:

{
  # Phase 1: CLIツール
  home.packages = with pkgs; [
    # ファイル管理・表示
    bat           # catの代替（シンタックスハイライト）
    eza           # lsの代替
    fd            # findの代替
    dust          # duの代替（ディスク使用量）
    hexyl         # hexダンプ
    duf           # duの代替 (直感的)
    fzf           # fuzzy finder

    # プロセス・システム情報
    procs         # psの代替

    # テキスト処理
    jq            # JSON処理

    # 開発ツール
    just          # コマンドランナー
    hyperfine     # ベンチマーク
    tealdeer      # tldr（簡易man）
    tokei         # コード統計

    # Git関連
    delta         # gitの差分表示
    jujutsu       # jj-cli: バージョン管理

    # ビルド・開発支援
    sccache       # コンパイラキャッシュ
    cachix        # Nixバイナリキャッシュ管理

    # ファイル操作
    kondo         # プロジェクトクリーナー
    miniserve     # HTTPファイルサーバー
    ffsend        # Firefox Send互換のファイル送信CLI
    entr          # ファイル変更監視・コマンド自動実行

    # ドキュメント
    typst         # typst-cli

    # ターミナルマルチプレクサ
    tmux

    # ユーティリティ
    comma         # nixのパッケージを一時的に実行 (, コマンド)
    pastel        # カラーツール
    imagemagick   # 画像操作ツール

    # ツールバージョン管理
    mise          # 言語バージョン管理

    # LLM agent cliツール
    # claude-code  # curlでnativeでインストール
    # gemini-cli   # 非推奨。antigravity-cli が後継
    rtk                # LLMトークン削減CLIプロキシ
    antigravity-cli    # gemini-cli の後継
    opencode
    github-copilot-cli

    # SNS
    twitter-cli

    # Bun
    bun

    # ウィンドウフォーカス
    hyprselect

    # キー入力表示 (wshowkeys) は configuration.nix の programs.wshowkeys で入れている

    # Obsidian Templater CLIレンダラー
    tp-render

    # その他
    trashy        # rmの代替（削除せずゴミ箱へ）
    timg          # sixel対応の画像ビューア
    sl            # 蒸気機関車
  ] ++ [
    # Nix関連 (flake inputsから取得して競合を回避)
    inputs.home-manager.packages.${pkgs.stdenv.hostPlatform.system}.home-manager

    # 天気
    inputs.weathr.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Obsidian LiveSync vault CLI (AIエージェント向け暗号化vaultアクセス)
    inputs.obsidian-vault-cli.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Discord CLI (discord_cli; discord_bridge同梱、Gatewayボット本体は未使用)
    inputs.discord-bridge.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # batの設定
  programs.bat = {
    enable = true;
    config = {
      theme = "TwoDark";
      pager = "less -FR";
    };
  };

  # ezaのエイリアスはshell.nixで設定

  # direnv（nix develop自動有効化）
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;  # キャッシュ機能付きのnix統合
    enableZshIntegration = false; # キャッシュ経由で手動管理（zsh.nix参照）
  };

  # bun グローバルパッケージの設定
  home.sessionPath = [ "$HOME/.bun/bin" ];
  home.sessionVariables = {
    BUN_INSTALL = "$HOME/.bun";
  };
}
