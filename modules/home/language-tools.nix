{ config, pkgs, ... }:

{
  # 言語ツール・ランタイム

  home.packages = with pkgs; [
    # Rust (rustupは既存のものを使用)
    # rust-analyzer  # VSCodeモジュールでインストール済み
    rustup

    # Python
    python3
    python3Packages.pip

    # Node.js / JavaScript
    nodejs
    # pnpm  # pacmanでインストール済み

    # Deno
    deno

    # Playwright (ブラウザ自動化)
    playwright-driver.browsers

    # Go
    go

    # その他の言語
    # julia  # pacmanでインストール済み

    # Common Lisp (pacmanでインストール済み)
    # sbcl
    # clisp
    # ecl

    # Scheme
    steel         # Rust製Scheme処理系

    # ビルドツール
    cmake
    gnumake
    pkg-config

    # C/C++
    # gccとclangは同時に入れると競合するため、clangのみ使用
     gcc
    #clang
    lldb

    # zig
    zig

    # Lean 4 (elan: rustup相当のバージョン管理ツール。lean-toolchainファイルで自動切り替え)
    elan
  ];

  # mise設定（既にshell.nixで初期化済み）
  # miseで管理されているツールは既存の設定を維持

  # Cargo config
  home.file.".cargo/config.toml".text = ''
    [alias]
    b = "build"
    bl = "build --release"

    c = "check"

    r = "run"
    rl = "run --release"

    s = "search"
    i = "install"

    up = "install-update"


    [build]
    jobs = 14
    rustc-wrapper = "${pkgs.sccache}/bin/sccache"
  '';

  # 言語ツールが自分で入れるコマンドの置き場。先頭ほど優先される
  # (~/.cargo/bin の cargo 版が Nix 版より優先されるので、同じものを両方に入れないこと)
  home.sessionPath = [
    "${config.home.homeDirectory}/.go/bin"     # go install
    "${config.home.homeDirectory}/.local/bin"  # claude などのネイティブインストーラ
    "${config.home.homeDirectory}/.cargo/bin"  # cargo install
  ];

  home.sessionVariables = {
    # Cargo
    CARGO_HOME = "${config.home.homeDirectory}/.cargo";

    # Go
    GOPATH = "${config.home.homeDirectory}/.go";

    # Deno
    DENO_INSTALL = "${config.home.homeDirectory}/.deno";

    # Playwright
    PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
    PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = "1";
  };
}
