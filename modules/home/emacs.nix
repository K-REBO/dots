{ config, pkgs, inputs, ... }:

let
  # EDITOR: ターミナル内で開く（gh/git 等の CLI ツール向け; -nw = no window）
  # VISUAL: GUI フレームを新規作成（ファイルマネージャ等の GUI アプリ向け; -c）
  # gh は GH_EDITOR → VISUAL → EDITOR の順に参照するため GH_EDITOR で明示上書き
  # -a "" はクォートが hm-session-vars.sh で壊れるため省略（daemon は systemd で常時起動）
  editorVariables = {
    EDITOR = "emacsclient -nw";
    VISUAL = "emacsclient -c";
    GH_EDITOR = "emacsclient -nw";
  };
in
{
  programs.emacs = {
    enable = true;
    # emacs-pgtk: ネイティブ Wayland 対応 + tree-sitter 有効（emacs30-pgtk は 2026-08 に emacs-pgtk へ統合）
    package = pkgs.emacs-pgtk;

    extraPackages = epkgs: with epkgs; [
      # tree-sitter grammars（全言語分を一括提供）
      treesit-grammars.with-all-grammars
      # typst は with-all-grammars に含まれない場合があるため明示的に追加
      (treesit-grammars.with-grammars (g: [ g.tree-sitter-typst ]))

      use-package
      magit
      which-key
      vertico
      orderless
      consult
      corfu
      cape
      treesit-auto
      rainbow-delimiters
      doom-themes
      doom-modeline
      nerd-icons
      treemacs
      treemacs-nerd-icons
      treemacs-magit
      nix-ts-mode
      zig-mode
      svelte-mode
      qml-mode
      markdown-mode
      obsidian
      calfw
      yasnippet
      yasnippet-snippets
      undo-tree
      flycheck
      flycheck-rust
      multiple-cursors
      drag-stuff
      typst-ts-mode
      nyan-mode
      dimmer
      beacon
      swiper
      ace-window
      fish-mode
      cuda-mode
      cython-mode
      scss-mode
      csv-mode

      # location note の地図表示検証用
      # eat: sixel対応ターミナルエミュレータ、pure elisp（TTYフレームでは画像オブジェクトが使えず background フォールバックに劣化するため不採用と判明、参考として残置）
      eat
      # kitty-graphics.el: overlay座標へ直接sixelバイトをemitする方式。Emacsの画像オブジェクトを介さないためTTYフレームの制約を回避できる見込み
      (pkgs.emacsPackages.callPackage ../../pkgs/emacs-kitty-graphics { })

      # Lean 4
      lsp-mode
      (pkgs.emacsPackages.callPackage ../../pkgs/emacs-lean4-mode { })
    ];
  };

  # LSP サーバー各種
  # (-nw モードのクリップボード連携に使う wl-clipboard は hyprland.nix で入れている)
  home.packages = with pkgs; [

    # Rust: rust-analyzer は rustup が提供するため除外

    # Zig
    zls

    # Nix
    nil

    # JavaScript / TypeScript
    typescript-language-server

    # HTML / CSS / JSON（vscode-langservers-extracted に含まれる）
    vscode-langservers-extracted

    # Python
    pyright

    # Bash / Shell
    bash-language-server

    # Go
    gopls

    # Svelte
    svelte-language-server

    # TOML
    taplo

    # YAML
    yaml-language-server

    # Markdown
    marksman

    # Typst
    tinymist
  ];

  # Emacs daemon（systemd user service）
  services.emacs = {
    enable = true;
    package = config.programs.emacs.finalPackage;
    defaultEditor = false;         # EDITOR は下記で -c フラグ付きに手動設定
    startWithUserSession = true;  # default.target 依存（graphical-session.target は Hyprland で未起動）
  };

  # シェル用と systemd ユーザーサービス用の両方に同じ値を設定する
  home.sessionVariables = editorVariables;
  systemd.user.sessionVariables = editorVariables;

  # シンボリックリンク（nix store外の実パスを参照）にすることで、init.el 編集時にrebuild不要にする
  home.file.".emacs.d/init.el".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/nix/config/emacs/init.el";
  home.file.".emacs.d/early-init.el".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/nix/config/emacs/early-init.el";

  xdg.desktopEntries.emacs = {
    name = "Emacs";
    genericName = "Text Editor";
    comment = "Edit text";
    # daemon が起動済みならそこに接続、未起動なら daemon を立ち上げて接続
    exec = "${config.programs.emacs.finalPackage}/bin/emacsclient -c -a \"\" %F";
    icon = "emacs";
    categories = [ "Development" "TextEditor" ];
    mimeType = [
      "text/english"
      "text/plain"
      "text/x-makefile"
      "text/x-c++hdr"
      "text/x-c++src"
      "text/x-chdr"
      "text/x-csrc"
      "text/x-java"
      "text/x-moc"
      "text/x-pascal"
      "text/x-tcl"
      "text/x-tex"
      "application/x-shellscript"
      "text/x-c"
      "text/x-c++"
    ];
  };
}
