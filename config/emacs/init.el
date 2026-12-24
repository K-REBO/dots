;; -*- lexical-binding: t; -*-

;; ============================================================
;; 基本設定
;; ============================================================
;; elgrep（依存パッケージ）が elgrep-data.el を lexical-binding クッキー無しで
;; 保存し直すため、その警告のみ抑制する
(setq warning-suppress-types (cons '(files missing-lexbind-cookie) (bound-and-true-p warning-suppress-types)))
(setq warning-suppress-log-types (cons '(files missing-lexbind-cookie) (bound-and-true-p warning-suppress-log-types)))
(setq inhibit-startup-message t) ; スタートアップ画面を非表示

;; ja_JP ロケールでは East Asian Ambiguous の文字（◎ ■ ↓ ≈ ─ など）を Emacs が 2 桁幅で
;; 扱うが、Alacritty は 1 桁で描画するため、表示がずれて文字が重なる。
;; 1 桁に固定する（C.UTF-8 の char-width との差分 752 文字。全角・絵文字などは変更しない）
(dolist (r '(
    (#xA1 . #xA3) (#xA7 . #xA8) (#xAA . #xAA) (#xAC . #xAE) (#xB0 . #xB4) (#xB6 . #xB6)
    (#xB8 . #xBA) (#xBC . #xBF) (#xC6 . #xC6) (#xD0 . #xD0) (#xD7 . #xD8) (#xE0 . #xE1)
    (#xE6 . #xE6) (#xE8 . #xEA) (#xEC . #xED) (#xF0 . #xF0) (#xF2 . #xF3) (#xF7 . #xFA)
    (#xFC . #xFC) (#xFE . #xFE) (#x101 . #x101) (#x111 . #x111) (#x113 . #x113) (#x11B . #x11B)
    (#x126 . #x127) (#x12B . #x12B) (#x131 . #x133) (#x138 . #x138) (#x13F . #x142) (#x144 . #x144)
    (#x148 . #x14B) (#x14D . #x14D) (#x152 . #x153) (#x166 . #x167) (#x16B . #x16B) (#x1CE . #x1CE)
    (#x1D0 . #x1D0) (#x1D2 . #x1D2) (#x1D4 . #x1D4) (#x1D6 . #x1D6) (#x1D8 . #x1D8) (#x1DA . #x1DA)
    (#x1DC . #x1DC) (#x251 . #x251) (#x261 . #x261) (#x2C4 . #x2C4) (#x2C7 . #x2C7) (#x2C9 . #x2CB)
    (#x2CD . #x2CD) (#x2D0 . #x2D0) (#x2D8 . #x2DB) (#x2DD . #x2DD) (#x2DF . #x2DF) (#x391 . #x3A1)
    (#x3A3 . #x3A9) (#x3B1 . #x3C1) (#x3C3 . #x3C9) (#x401 . #x401) (#x410 . #x44F) (#x451 . #x451)
    (#x2010 . #x2010) (#x2013 . #x2016) (#x2018 . #x2019) (#x201C . #x201D) (#x2020 . #x2022) (#x2024 . #x2027)
    (#x2030 . #x2030) (#x2032 . #x2033) (#x2035 . #x2035) (#x203B . #x203B) (#x203E . #x203E) (#x2074 . #x2074)
    (#x207F . #x207F) (#x2081 . #x2084) (#x20AC . #x20AC) (#x2103 . #x2103) (#x2105 . #x2105) (#x2109 . #x2109)
    (#x2113 . #x2113) (#x2116 . #x2116) (#x2121 . #x2122) (#x2126 . #x2126) (#x212B . #x212B) (#x2153 . #x2154)
    (#x215B . #x215E) (#x2160 . #x216B) (#x2170 . #x2179) (#x2189 . #x2189) (#x2190 . #x2199) (#x21B8 . #x21B9)
    (#x21D2 . #x21D2) (#x21D4 . #x21D4) (#x21E7 . #x21E7) (#x2200 . #x2200) (#x2202 . #x2203) (#x2207 . #x2208)
    (#x220B . #x220B) (#x220F . #x220F) (#x2211 . #x2212) (#x2215 . #x2215) (#x221A . #x221A) (#x221D . #x2220)
    (#x2223 . #x2223) (#x2225 . #x2225) (#x2227 . #x222C) (#x222E . #x222E) (#x2234 . #x2237) (#x223C . #x223D)
    (#x2248 . #x2248) (#x224C . #x224C) (#x2252 . #x2252) (#x2260 . #x2261) (#x2264 . #x2267) (#x226A . #x226B)
    (#x226E . #x226F) (#x2282 . #x2283) (#x2286 . #x2287) (#x2295 . #x2295) (#x2299 . #x2299) (#x22A5 . #x22A5)
    (#x22BF . #x22BF) (#x2312 . #x2312) (#x2460 . #x24E9) (#x24EB . #x254B) (#x2550 . #x2573) (#x2580 . #x258F)
    (#x2592 . #x2595) (#x25A0 . #x25A1) (#x25A3 . #x25A9) (#x25B2 . #x25B3) (#x25B6 . #x25B7) (#x25BC . #x25BD)
    (#x25C0 . #x25C1) (#x25C6 . #x25C8) (#x25CB . #x25CB) (#x25CE . #x25D1) (#x25E2 . #x25E5) (#x25EF . #x25EF)
    (#x2605 . #x2606) (#x260E . #x260F) (#x261C . #x261C) (#x261E . #x261E) (#x2640 . #x2640) (#x2642 . #x2642)
    (#x2660 . #x2661) (#x2663 . #x2665) (#x2667 . #x266A) (#x266C . #x266D) (#x266F . #x266F) (#x269E . #x269F)
    (#x26BF . #x26BF) (#x26C6 . #x26CD) (#x26CF . #x26D3) (#x26D5 . #x26E1) (#x26E3 . #x26E3) (#x26E8 . #x26E9)
    (#x26EB . #x26F1) (#x26F4 . #x26F4) (#x26F6 . #x26F9) (#x26FB . #x26FC) (#x26FE . #x26FF) (#x273D . #x273D)
    (#x2776 . #x277F) (#x2B56 . #x2B59) (#x3248 . #x324F)))
  (set-char-table-range char-width-table r 1))

(setq make-backup-files nil)     ; バックアップファイル（~）を作らない
(setq auto-save-default nil)     ; 自動保存ファイルを作らない
(setq create-lockfiles nil)      ; ロックファイル（.#）を作らない

;; ファイルを再度開いたとき前回のカーソル位置を復元
(save-place-mode t)

;; 外部でファイルが変更された場合に自動で再読み込み
(global-auto-revert-mode t)
;; dired バッファも自動更新
(setq global-auto-revert-non-file-buffers t)

;; ビープ音・警告音を完全に無効化
(setq ring-bell-function 'ignore)
(setq visible-bell nil)

;; ============================================================
;; UI
;; ============================================================
(menu-bar-mode -1)               ; メニューバーを非表示
(tool-bar-mode -1)               ; ツールバーを非表示
(scroll-bar-mode -1)             ; スクロールバーを非表示
(column-number-mode t)           ; モードラインに列番号を表示
(show-paren-mode t)              ; 対応する括弧をハイライト
(global-display-line-numbers-mode t) ; 全バッファで行番号を表示

;; ============================================================
;; tab-bar: タブ管理（ビルトイン、-nw 対応）
;; ============================================================
(tab-bar-mode 1)
(setq tab-bar-show              1)    ; タブが2つ以上のときだけ表示
(setq tab-bar-tab-hints         nil)  ; 番号は format 関数で付与
(setq tab-bar-close-button-show nil)  ; [x] ボタン非表示（TUI 向け）
(setq tab-bar-new-button-show   nil)  ; [+] ボタン非表示（TUI 向け）
(setq tab-bar-new-tab-choice    t)    ; 新タブはカレントバッファを複製
(setq tab-bar-separator         "")   ; タブ間の区切りはフェイスで表現

;; " N:name " 形式で余白付き表示
(defun my/tab-bar-tab-format (tab i)
  (let ((name   (alist-get 'name tab))
        (active (eq (car tab) 'current-tab)))
    (propertize (format " %d:%s " i name)
                'face (if active 'tab-bar-tab 'tab-bar-tab-inactive))))
(setq tab-bar-tab-name-format-function #'my/tab-bar-tab-format)

;; doom-dracula に合わせた配色（テーマ読み込み後に適用）
(with-eval-after-load 'doom-themes
  (set-face-attribute 'tab-bar nil
                      :background "#282a36" :foreground "#6272a4" :box nil)
  (set-face-attribute 'tab-bar-tab nil
                      :background "#bd93f9" :foreground "#282a36" :weight 'bold :box nil)
  (set-face-attribute 'tab-bar-tab-inactive nil
                      :background "#44475a" :foreground "#6272a4" :weight 'normal :box nil))

;; ============================================================
;; インデント
;; ============================================================
(setq-default indent-tabs-mode t)   ; タブ文字を使用（デフォルト）
(setq-default tab-width 4)          ; タブ幅を4に設定

;; CC Mode (classic) の indent offset を統一
(setq c-basic-offset 4)

;; c++-ts-mode / c-ts-mode のオフセットを tab-width に統一
;; c-ts-mode-indent-offset のデフォルトが 2 のためスペース挿入になる
(setq-default c-ts-mode-indent-offset 4)

;; スペースインデントが仕様上必須なモード
(defvar my/space-indent-modes
  '(yaml-mode yaml-ts-mode python-mode python-ts-mode)
  "スペースインデントが仕様上必須なモードのリスト。")

;; hack-local-variables-hook で適用：.dir-locals.el より後に実行されるため
;; editorconfig 等による上書きを防げる
(defun my/enforce-tab-indent ()
  (unless (apply #'derived-mode-p my/space-indent-modes)
    (setq-local indent-tabs-mode t)))

(add-hook 'hack-local-variables-hook #'my/enforce-tab-indent)

;; ============================================================
;; whitespace-mode: 空白文字の可視化
;; スペース → · タブ → » 行末空白 → _ 長すぎる行 → 赤ハイライト
;; ============================================================
(use-package whitespace
  :ensure nil
  :hook (prog-mode . whitespace-mode)
  :custom
  (whitespace-style '(face tabs tab-mark spaces space-mark trailing))
  (whitespace-space-regexp "\\(\u3000+\\|[[:space:]]+\\)")
  (whitespace-display-mappings
   '((space-mark   ?\   [?\u00b7])      ; スペース → ·
     (space-mark   ?\u3000 [?\u25a1])   ; 全角スペース → □
     (tab-mark     ?\t  [?\u00bb ?\t])  ; タブ → »
     (newline-mark ?\n  [?$ ?\n]))))

;; ============================================================
;; キーバインド調整
;; C-h は visual-replace（VSCode 風置換）に割り当て（Consult 節の後で定義）
;; 単語削除は M-DEL、ヘルプは F1 で代替
;; ============================================================
(global-set-key (kbd "<f1>") 'help-command)

;; C-a: スマートな行頭移動
;; - 行頭（列0）にいる場合 → インデント先頭（最初の非空白文字）へ
;; - それ以外 → 行頭（列0）へ
(defun my/smart-beginning-of-line ()
  (interactive)
  (if (bolp)
      (back-to-indentation)
    (beginning-of-line)))
(global-set-key (kbd "C-a") #'my/smart-beginning-of-line)

;; ============================================================
;; 入力メソッド
;; C-\ で Emacs 組み込み IME が起動するのを無効化
;; 日本語入力は fcitx5（GUI）を使用する
;; ============================================================
(setq default-input-method nil)

;; ============================================================
;; use-package の初期化
;; ============================================================
(require 'use-package)

;; ============================================================
;; テーマ（doom-dracula）
;; ============================================================
(use-package doom-themes
  :config
  (setq doom-themes-enable-bold t
        doom-themes-enable-italic t)
  (load-theme 'doom-dracula t)
  ;; org-mode のフォント設定を最適化
  (doom-themes-org-config))

;; ============================================================
;; nyan-mode: モードラインにニャンキャットでスクロール位置を表示
;; ============================================================
(use-package nyan-mode
  :config
  (when (display-graphic-p)
    (nyan-mode t)))

;; ============================================================
;; doom-modeline: リッチなモードライン
;; 初回は M-x nerd-icons-install-fonts を実行してフォントを導入する
;; ============================================================
(use-package doom-modeline
  :hook (after-init . doom-modeline-mode)
  :custom
  (doom-modeline-height 25)
  (doom-modeline-bar-width 4)
  (doom-modeline-buffer-file-name-style 'truncate-upto-project))

;; ============================================================
;; treemacs: ファイルツリー（F8 で開閉）
;; ============================================================
(use-package treemacs
  :bind ("<f8>" . treemacs))

;; 端末でもアイコンが出るよう Nerd Font のテーマを使う
(use-package treemacs-nerd-icons
  :after treemacs
  :config
  (treemacs-load-theme "nerd-icons"))

;; magit の操作後にツリーの git 状態を更新
(use-package treemacs-magit
  :after (treemacs magit))

;; ============================================================
;; dimmer: 非アクティブウィンドウを薄暗く表示してフォーカスを明確化
;; ============================================================
(use-package dimmer
  :config
  (dimmer-configure-which-key)   ; which-key ポップアップは除外
  (dimmer-configure-magit)       ; magit バッファは除外
  (setq dimmer-fraction 0.4)     ; 0.0（変化なし）〜1.0（完全に暗く）、0.4 が自然
  (dimmer-mode t))

;; ============================================================
;; Rainbow Delimiters: 対応する括弧を深さごとに色分け
;; truecolor ターミナルでも機能するよう after-init で明示的に色を設定
;; 9色は xterm 216色キューブに丸め込み済みの値を直接指定（emacs -nw で
;; 近似誤差なく描画される）。隣接 depth の色相差が約160°になるよう、
;; depth への割り当て順を色相環上でかけ離して選んである。
;; 彩度100%の原色だと目が疲れるため、Dracula本家と同じ明度帯(L≈76)に
;; 揃えたパステル調にしている。
;; ============================================================
(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode)
  :config
  (add-hook 'after-init-hook
            (lambda ()
              (set-face-foreground 'rainbow-delimiters-depth-1-face "#ff8787")
              (set-face-foreground 'rainbow-delimiters-depth-2-face "#87ffd7")
              (set-face-foreground 'rainbow-delimiters-depth-3-face "#ff87d7")
              (set-face-foreground 'rainbow-delimiters-depth-4-face "#87ff87")
              (set-face-foreground 'rainbow-delimiters-depth-5-face "#d787ff")
              (set-face-foreground 'rainbow-delimiters-depth-6-face "#d7ff87")
              (set-face-foreground 'rainbow-delimiters-depth-7-face "#8787ff")
              (set-face-foreground 'rainbow-delimiters-depth-8-face "#ffd787")
              (set-face-foreground 'rainbow-delimiters-depth-9-face "#87d7ff"))))

;; ============================================================
;; Beacon: スクロール後にカーソル位置をフラッシュで強調
;; ============================================================
(use-package beacon
  :config
  (beacon-mode t))

;; ============================================================
;; Swiper: isearch をリッチな候補一覧で置き換え
;; ============================================================
(use-package swiper
  :bind ("C-r" . swiper))

;; ============================================================
;; ace-window: ウィンドウ切り替えをキー一発で選択
;; C-x o でウィンドウ選択オーバーレイを表示（常にラベルを出す）
;; ============================================================
(use-package ace-window
  :bind ("C-x o" . ace-window)
  :custom
  (aw-keys '(?j ?k ?l ?i ?o ?h ?y ?u ?p))
  (aw-dispatch-always t)  ; 2枚でも必ずラベルを出す（treemacs への移動用）
  (aw-scope 'frame)       ; 現在のフレームだけを対象にする
  :custom-face
  (aw-leading-char-face ((t (:height 10.0 :foreground "#f1fa8c" :weight bold))))
  :config
  ;; treemacs が aw-ignored-buffers に treemacs-mode を push して候補から外すため、
  ;; ace-window 実行の直前に取り除く（ace-window でも treemacs を選べるようにする）
  (advice-add 'ace-window :before
              (lambda (&rest _)
                (setq aw-ignored-buffers (delq 'treemacs-mode aw-ignored-buffers)))))

;; ============================================================
;; ターミナル（-nw）起動時の設定
;; zsh alias: emacs='emacs -nw' でターミナル起動をデフォルトとする
;; ============================================================

;; fcitx5 が日本語テキスト確定後に M-c (内部値 134217827) を追加送信し
;; xterm-translate-bracketed-paste が wrong-type-argument で落ちる問題を修正
;; テキスト自体は確定前に挿入済みのため、このイベントを捨てても問題ない
(with-eval-after-load 'xterm
  (advice-add 'xterm-translate-bracketed-paste
              :around
              (lambda (orig event)
                (condition-case nil
                    (funcall orig event)
                  (wrong-type-argument nil)))))

;; 背景透過: doom-dracula がセットする背景色をテーマロード後に上書きし、
;; ターミナルエミュレータ側の透過設定を活かす
;; デーモン運用では TTY フレームが after-init 後に作られる。Emacs 31 は端末から
;; 取得した背景色 (#380C2A) をそのまま使い、256 色モードでは最寄りの暗赤
;; (color-52) に丸められて画面が赤くなるため、フレーム作成時にも適用する
(defun my/terminal-transparent-bg (&optional frame)
  (let ((f (or frame (selected-frame))))
    (unless (display-graphic-p f)
      (set-face-background 'default "unspecified-bg" f)
      (set-face-background 'fringe "unspecified-bg" f))))

(add-hook 'after-init-hook #'my/terminal-transparent-bg)
(add-hook 'after-make-frame-functions #'my/terminal-transparent-bg)

(unless (display-graphic-p)
  (xterm-mouse-mode 1) ; マウス操作を有効化
  ;; マウスホイールでスクロール
  (global-set-key (kbd "<mouse-4>") 'scroll-down-line)
  (global-set-key (kbd "<mouse-5>") 'scroll-up-line)

  ;; システムクリップボード連携（wl-copy / wl-paste 経由）
  ;; GUI モードは Emacs が自動で連携するため不要
  (defvar my/wl-copy-process nil)

  (defun my/wl-copy (text)
    "テキストを wl-copy でシステムクリップボードに書き込む"
    (setq my/wl-copy-process
          (make-process :name "wl-copy"
                        :buffer nil
                        :command '("wl-copy" "-f" "-n")
                        :connection-type 'pipe
                        :noquery t))
    (process-send-string my/wl-copy-process text)
    (process-send-eof my/wl-copy-process))

  (defun my/wl-paste ()
    "wl-paste からシステムクリップボードを読み込む"
    ;; 自分自身がコピー中の場合は nil を返して二重取得を防ぐ
    (unless (and my/wl-copy-process
                 (process-live-p my/wl-copy-process))
      (shell-command-to-string "wl-paste -n | tr -d \r")))

  (setq interprogram-cut-function   #'my/wl-copy)
  (setq interprogram-paste-function #'my/wl-paste))

;; ============================================================
;; GUI 起動時のみフォントサイズ設定
;; ============================================================
(when (display-graphic-p)
  (set-face-attribute 'default nil :height 130))

;; ============================================================
;; electric-pair-mode: 括弧・クォートの自動補完（組み込み）
;; () [] {} "" '' `` を入力すると閉じ括弧を自動挿入
;; ============================================================
(electric-pair-mode t)

;; ============================================================
;; yasnippet: スニペット展開（TAB で展開）
;; ============================================================
(use-package yasnippet
  :config
  (yas-global-mode t))

;; yasnippet-snippets: 各言語の公式スニペット集
(use-package yasnippet-snippets)

;; ============================================================
;; undo-tree: undo 履歴をツリー構造で管理・可視化
;; C-x u でツリー表示、分岐した編集履歴を復元可能
;; ============================================================
(use-package undo-tree
  :config
  (global-undo-tree-mode)
  ;; undo-tree の履歴ファイルを一箇所にまとめる
  (setq undo-tree-history-directory-alist '(("." . "~/.emacs.d/undo-tree"))))

;; ============================================================
;; flycheck: リアルタイムのエラー・警告表示
;; ============================================================
(use-package flycheck
  :hook (after-init . global-flycheck-mode))

;; flycheck-rust: 親ディレクトリを遡って Cargo.toml を探す
(use-package flycheck-rust
  :after flycheck
  :hook (rust-ts-mode . flycheck-rust-setup))

;; ============================================================
;; multiple-cursors: 複数カーソル編集
;; C-c m l : 選択行に複数カーソル
;; C-c m n : 次の同一単語にカーソル追加
;; C-c m p : 前の同一単語にカーソル追加
;; C-c m a : バッファ内の全同一単語にカーソル追加
;; ============================================================
(use-package multiple-cursors
  :bind (("C-c m l" . mc/edit-lines)
         ("C-c m n" . mc/mark-next-like-this)
         ("C-c m p" . mc/mark-previous-like-this)
         ("C-c m a" . mc/mark-all-like-this)))

;; ============================================================
;; drag-stuff: 行・選択範囲を M-up / M-down で入れ替え
;; ============================================================
(use-package drag-stuff
  :demand t
  :config
  (drag-stuff-global-mode t)
  (define-key drag-stuff-mode-map (kbd "M-p") #'drag-stuff-up)
  (define-key drag-stuff-mode-map (kbd "M-n") #'drag-stuff-down))

;; ============================================================
;; Eglot: LSP クライアント（Emacs 29+ 組み込み）
;; ============================================================
(use-package eglot
  :hook
  ((rust-ts-mode       . eglot-ensure) ; rust-analyzer
   (zig-mode           . eglot-ensure) ; zls
   (nix-ts-mode        . eglot-ensure) ; nil
   (js-ts-mode         . eglot-ensure) ; typescript-language-server
   (typescript-ts-mode . eglot-ensure) ; typescript-language-server
   (tsx-ts-mode        . eglot-ensure) ; typescript-language-server
   (python-ts-mode     . eglot-ensure) ; pyright
   (bash-ts-mode       . eglot-ensure) ; bash-language-server
   (sh-mode            . eglot-ensure) ; bash-language-server
   (go-ts-mode         . eglot-ensure) ; gopls
   (html-mode          . eglot-ensure) ; vscode-html-language-server
   (mhtml-mode         . eglot-ensure) ; vscode-html-language-server
   (json-ts-mode       . eglot-ensure) ; vscode-json-language-server
   (svelte-mode        . eglot-ensure) ; svelte-language-server
   (toml-ts-mode       . eglot-ensure) ; taplo
   (yaml-ts-mode       . eglot-ensure) ; yaml-language-server
   (markdown-mode      . eglot-ensure) ; marksman
   (css-ts-mode        . eglot-ensure) ; vscode-css-language-server
   (css-mode           . eglot-ensure) ; vscode-css-language-server
   (scss-mode          . eglot-ensure) ; vscode-css-language-server
   (typst-ts-mode      . eglot-ensure)) ; tinymist
  :config
  ;; nix-ts-mode → nil LSP サーバー
  (add-to-list 'eglot-server-programs '(nix-ts-mode . ("nil")))
  ;; svelte-mode → svelte-language-server
  (add-to-list 'eglot-server-programs '(svelte-mode . ("svelteserver" "--stdio")))
  ;; markdown-mode → marksman
  (add-to-list 'eglot-server-programs '(markdown-mode . ("marksman" "server")))
  ;; typst-ts-mode → tinymist
  (add-to-list 'eglot-server-programs '(typst-ts-mode . ("tinymist"))))

;; ============================================================
;; Magit: Git クライアント
;; ============================================================
(use-package magit
  :bind ("C-x g" . magit-status))

;; ============================================================
;; which-key: キーバインドのヒントをポップアップ表示
;; C-c ? : 現在のメジャーモードのキー一覧をポップアップ表示（全キー+説明は F1 m）
;; treemacs では ? で専用のヘルプ（hydra）も開く
;; ============================================================
(use-package which-key
  :bind ("C-c ?" . which-key-show-major-mode)
  :config
  (which-key-mode))

;; ============================================================
;; Vertico: ミニバッファの補完 UI
;; ============================================================
(use-package vertico
  :config
  (vertico-mode))

;; ============================================================
;; Orderless: スペース区切りで絞り込める補完スタイル
;; ============================================================
(use-package orderless
  :custom
  ;; orderless: スペース区切りで絞り込み
  ;; orderless-flex: 文字順が合えばハイフンや区切りを無視してマッチ
  (completion-styles '(orderless basic))
  (orderless-matching-styles '(orderless-literal
                                orderless-prefixes
                                orderless-flex)))

;; ============================================================
;; Consult: バッファ・ファイル・行の検索・ナビゲーション
;; ============================================================
(use-package consult
  :bind (("C-s"   . consult-line)   ; 行検索
         ("C-x b" . consult-buffer))) ; バッファ切替

;; ============================================================
;; C-s(consult-line) で絞り込み → C-h で置換モード
;; 入力した文字列をリテラルな検索語にして、置換語を聞き、
;; 一件ずつ表示して RET で置換して次へ進む（C-n/↓/TAB: スキップ, C-p/↑: ひとつ戻る, !: 残り全部, q/ESC: 終了）
;; C-h 単独で押すと consult-line が開くので C-h C-h でも入れる
;; ミニバッファ内の C-h は consult-line 以外では従来どおり単語削除
;; ============================================================
(defvar my/replace-map
  (let ((map (copy-keymap query-replace-map)))
    (define-key map "\r" 'act)       ; RET = 置換して次へ
    (define-key map [return] 'act)
    ;; 次/前の候補への移動（置換せずスキップ / ひとつ戻る）
    (dolist (k (list "\C-n" [down] "\t")) (define-key map k 'skip))
    (dolist (k (list "n" "\d" [delete])) (define-key map k nil)) ; n/DEL のスキップは無効化
    (dolist (k (list "\C-p" [up] "\e[Z" [backtab])) (define-key map k 'backup))
    map)
  "RET で一件ずつ置換する query-replace 用キーマップ。")

(defun my/replace-literal (from)
  (let* ((to (read-string (format-prompt "%s を置換" nil from)))
         (query-replace-map my/replace-map)
         (case-fold-search case-fold-search))
    (perform-replace from to t nil nil)))

(defun my/consult-line-to-replace ()
  "consult-line 中なら入力語で置換モードへ。それ以外は単語削除。"
  (interactive)
  (if (eq minibuffer-history-variable 'consult--line-history)
      (let ((from (substring-no-properties (minibuffer-contents))))
        (if (string-empty-p from)
            (user-error "検索語を入力してください")
          (run-at-time 0 nil #'my/replace-literal from)
          (abort-recursive-edit)))
    (call-interactively #'backward-kill-word)))

(with-eval-after-load 'vertico
  (define-key vertico-map (kbd "C-h") #'my/consult-line-to-replace))
(global-set-key (kbd "C-h") #'consult-line)

;; ============================================================
;; チートシート: 起動時に表示（F2 でいつでも再表示、q で閉じる）
;; ============================================================
(defconst my/cheatsheet-text
  "  Emacs チートシート                      q: 閉じる / F2: 再表示

■ ヘルプ
  F1 m        現在のモードの説明 + 全キー一覧
  C-c ?       現在のモードのキー一覧（ポップアップ。C-h でページ送り）
  F1 k        キーの説明      F1 f / F1 v   関数 / 変数の説明
  treemacs で ?  treemacs 専用ヘルプ

■ 検索・置換
  C-s         行検索 (consult-line)    C-r  swiper
  C-s → C-h   入力語で置換モード     RET:置換して次へ  C-n/↓/TAB:スキップ
                                       C-p/↑:ひとつ戻る  !:残り全部  q:終了
  C-h         consult-line（C-h C-h でも置換へ入れる）
  M-. / M-?   定義 / 参照へ (xref)    C-c p  定義を覗く

■ 移動・ウィンドウ
  C-x o       ace-window（ラベルのキーでウィンドウ選択。treemacs も可）
  C-x b       バッファ切替 (consult-buffer)
  F8          treemacs 開閉     C-a  スマート行頭    C-l  画面中央/上/下

■ 編集
  M-p / M-n   行・選択範囲を上下に移動 (drag-stuff)
  C-c m l/n/p/a   multiple-cursors（行 / 次 / 前 / 全て）
  C-x g       magit

■ Obsidian
  C-c o d  デイリーノート   C-c o n  新規   C-c o u  ユニーク
  C-c o j  ジャンプ         C-c o c  カレンダー
"
  "起動時に表示するキーバインドのチートシート。")

(defun my/cheatsheet ()
  "チートシートのバッファを表示する。"
  (interactive)
  (let ((buf (get-buffer-create "*Cheatsheet*")))
    (with-current-buffer buf
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert my/cheatsheet-text))
      (special-mode)
      (goto-char (point-min)))
    (if (called-interactively-p 'any) (pop-to-buffer buf) buf)))

(global-set-key (kbd "<f2>") #'my/cheatsheet)
;; 起動時（emacs / emacs --daemon のどちらも）に *scratch* の代わりに表示する
(setq initial-buffer-choice #'my/cheatsheet)
(add-hook 'server-after-make-frame-hook
          (lambda ()
            (when (equal (buffer-name) "*scratch*")
              (switch-to-buffer (my/cheatsheet)))))

;; ============================================================
;; xref: 定義・参照の一覧を C-s と同じ consult の UI で表示
;; ============================================================
(setq xref-show-xrefs-function       #'consult-xref  ; M-?
      xref-show-definitions-function #'consult-xref) ; M-.（候補が複数のとき）

;; C-c p : カーソル位置の定義を下部の小窓で覗く（q / C-g / C-c p で閉じる）
(defvar my/peek-window nil)
(defvar my/peek-origin nil)

(defun my/peek-close ()
  "定義の小窓を閉じ、元のウィンドウに戻る。"
  (interactive)
  (when (window-live-p my/peek-window)
    (delete-window my/peek-window))
  (when (window-live-p my/peek-origin)
    (select-window my/peek-origin))
  (setq my/peek-window nil))

(defun my/peek-definition ()
  "定義を下部の小窓に表示してフォーカスする。"
  (interactive)
  (if (window-live-p my/peek-window)
      (my/peek-close)
    (let* ((backend (or (xref-find-backend)
                        (user-error "定義を検索できません（M-x eglot を確認）")))
           (id (or (xref-backend-identifier-at-point backend)
                   (user-error "カーソル位置にシンボルがありません")))
           (item (or (car (xref-backend-definitions backend id))
                     (user-error "定義が見つかりません")))
           (marker (xref-location-marker (xref-item-location item))))
      (setq my/peek-origin (selected-window))
      (setq my/peek-window
            (display-buffer-in-side-window
             (marker-buffer marker)
             '((side . bottom) (window-height . 0.3))))
      (select-window my/peek-window)
      (goto-char marker)
      (recenter 2)
      ;; 小窓にフォーカスがある間だけ q / C-g を「閉じる」にする
      (set-transient-map
       (let ((map (make-sparse-keymap)))
         (define-key map (kbd "q") #'my/peek-close)
         (define-key map (kbd "C-g") #'my/peek-close)
         map)
       (lambda () (eq (selected-window) my/peek-window))))))

(global-set-key (kbd "C-c p") #'my/peek-definition)

;; ============================================================
;; Corfu: モダンな補完 UI（completion-at-point ベース）
;; ============================================================
(use-package corfu
  :custom
  (corfu-auto t)           ; 自動でポップアップ
  (corfu-auto-delay 0.2)   ; 入力から表示までの遅延（秒）
  (corfu-auto-prefix 2)    ; 何文字入力で候補を出すか
  (corfu-cycle t)          ; 候補リストを循環
  :config
  ;; Emacs 31 で TTY のネイティブ child frame 対応が入ったため、
  ;; 旧来の overlay ハックである corfu-terminal は不要（併用すると
  ;; ポップアップの背景色計算が壊れ画面が赤くなる不具合の原因になる）
  (global-corfu-mode))

;; ============================================================
;; Cape: 補完ソースの追加（ファイルパス・バッファ内単語など）
;; ============================================================
(use-package cape
  :config
  (add-to-list 'completion-at-point-functions #'cape-file)    ; ファイルパス補完
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)) ; バッファ内単語補完

;; ============================================================
;; treesit-auto: Tree-sitter による文法ハイライトを自動適用
;; rust / markdown は treesit-auto に含まれる
;; ============================================================
(use-package treesit-auto
  :config
  (global-treesit-auto-mode))

;; ============================================================
;; nix-ts-mode: Nix ファイルのシンタックスハイライト
;; ============================================================
(use-package nix-ts-mode
  :mode "\\.nix\\'")

;; ============================================================
;; zig-mode: Zig ファイルのシンタックスハイライト
;; ============================================================
(use-package zig-mode
  :mode "\\.zig\\'")

;; ============================================================
;; lean4-mode: Lean 4 定理証明支援系。lsp-mode を内蔵し .lean を
;; 開くと自動でLSP接続・補完・Info-View(C-c C-i)が有効になる
;; ============================================================
(use-package lean4-mode
  :commands lean4-mode
  :mode ("\\.lean\\'" . lean4-mode))

;; ============================================================
;; yaml-ts-mode: .yaml / .yml 両方に適用（treesit-auto の補完）
;; ============================================================
(use-package yaml-ts-mode
  :mode (("\\.yaml\\'" . yaml-ts-mode)
         ("\\.yml\\'"  . yaml-ts-mode)))

;; ============================================================
;; svelte-mode: Svelte ファイルのシンタックスハイライト
;; ============================================================
(use-package svelte-mode
  :mode "\\.svelte\\'")

;; ============================================================
;; typst-ts-mode: Typst ファイルのシンタックスハイライト・LSP
;; ============================================================
(use-package typst-ts-mode
  :mode "\\.typ\\'"
  :config
  (defun my/typst-apply-overlays ()
    "treesit クエリで heading/strong を overlay で強調（font-lock を回避）"
    (when (treesit-available-p)
      (remove-overlays (point-min) (point-max) 'my-typst t)
      (let ((root (treesit-buffer-root-node 'typst)))
        (dolist (capture (treesit-query-capture
                          root
                          '((heading)  @heading
                            (strong)   @strong
                            (raw_blck) @raw
                            (raw_span) @raw)))
          (let* ((type (car capture))
                 (node (cdr capture))
                 (face (pcase type
                         ('heading 'font-lock-keyword-face)
                         ('strong  'bold)
                         ('raw     'font-lock-string-face)))
                 (ov (make-overlay (treesit-node-start node)
                                   (treesit-node-end node))))
            (overlay-put ov 'my-typst t)
            (overlay-put ov 'face face))))))

  (add-hook 'typst-ts-mode-hook
            (lambda ()
              (my/typst-apply-overlays)
              ;; バッファ変更後に再適用
              (add-hook 'after-change-functions
                        (lambda (&rest _)
                          (my/typst-apply-overlays))
                        nil t))))

;; ============================================================
;; image-mode: 画像ビューア（組み込み）
;; PNG / JPG / GIF / SVG / WebP 等を直接表示
;; n / p で次・前の画像、+ / - でズーム、r で回転
;; ============================================================
(use-package image-mode
  :ensure nil
  :custom
  (image-use-external-converter t)) ; ImageMagick で未対応フォーマットも表示

;; ============================================================
;; markdown-mode: Markdown ファイルのシンタックスハイライト
;; ============================================================
(use-package markdown-mode
  :mode (("\\.md\\'"       . markdown-mode)
         ("\\.markdown\\'" . markdown-mode))
  :custom
  ;; コードブロック内を対応するメジャーモードでハイライト
  (markdown-fontify-code-blocks-natively t)
  ;; $...$ / $$...$$ の数式をハイライト
  (markdown-enable-math t)
  ;; 見出し・太字・斜体などのフォントを強調表示
  (markdown-header-scaling nil)
  (markdown-hide-markup nil)
  ;; RET でリストを継続（indent-and-new-item が必要）
  (markdown-indent-on-enter 'indent-and-new-item)
  ;; [[wikilink]] を認識させる（markdown-wiki-link-p / obsidian-follow-link-at-point が依存、デフォルト nil）
  (markdown-enable-wiki-links t)
  ;; 配色: Claude Code（ターミナル）の Markdown 表示に合わせて控えめにする
  ;; 見出しは太字のみ（色・背景・拡大なし）、コードは背景なし、リンクは下線
  :custom-face
  (markdown-header-face-1 ((t (:foreground "#f8f8f2" :weight bold :slant italic :underline t :height 1.0))))
  (markdown-header-face-2 ((t (:foreground "#f8f8f2" :weight bold :height 1.0))))
  (markdown-header-face-3 ((t (:foreground "#f8f8f2" :weight bold :height 1.0))))
  (markdown-header-face-4 ((t (:foreground "#f8f8f2" :weight bold :height 1.0))))
  (markdown-header-face-5 ((t (:foreground "#f8f8f2" :weight bold :height 1.0))))
  (markdown-header-face-6 ((t (:foreground "#f8f8f2" :weight bold :height 1.0))))
  (markdown-header-delimiter-face ((t (:foreground "#808080" :weight bold))))
  (markdown-inline-code-face ((t (:foreground "#b1b9f9" :background unspecified))))
  (markdown-code-face ((t (:background unspecified :extend nil))))
  (markdown-pre-face ((t (:foreground "#b1b9f9" :background unspecified))))
  (markdown-link-face ((t (:foreground "#87afff" :underline t))))
  (markdown-url-face ((t (:foreground "#808080"))))
  (markdown-wiki-link-face ((t (:foreground "#87afff" :underline t))))
  (markdown-bold-face ((t (:weight bold))))
  (markdown-italic-face ((t (:slant italic))))
  (markdown-blockquote-face ((t (:foreground "#808080" :slant italic))))
  (markdown-hr-face ((t (:foreground "#585858"))))
  (markdown-markup-face ((t (:foreground "#808080"))))
  (markdown-list-face ((t (:inherit default))))
  (markdown-language-keyword-face ((t (:foreground "#808080"))))
  (markdown-table-face ((t (:inherit default))))
  :config
  ;; ``` 入力時に閉じブロックを自動挿入してカーソルを中に置く
  (defun my/markdown-electric-code-block ()
    (when (looking-back "^```" (line-beginning-position))
      (save-excursion
        (insert "\n\n```"))))
  (add-hook 'markdown-mode-hook
            (lambda ()
              ;; electric-indent-mode が markdown-enter-key と干渉して二重改行になるため無効化
              (electric-indent-local-mode -1)
              ;; ` の自動ペア補完（インラインコード用）
              (setq-local electric-pair-pairs
                          (append electric-pair-pairs '((?` . ?`))))
              (add-hook 'post-self-insert-hook
                        #'my/markdown-electric-code-block nil t))))

;; ============================================================
;; md-table: Markdown テーブルを罫線で表示（mdtt 風、表示だけ変換）
;; - ファイルの中身は変えず overlay で ┌─┬─┐ │ │ └─┴─┘ に見せる
;; - 全角は string-width で 2 桁として列幅を計算
;; - 区切り行の :--- / :---: / ---: で左/中央/右寄せ
;; - ウィンドウ幅を超える場合は長い列をセル内で折り返す
;; - カーソルがある表は生の Markdown に戻す（編集用）
;; - C-c t でモード切替
;; ============================================================
(defun my/md-table--split (line)
  "LINE を | で分割してセル文字列のリストを返す。\\| とコード内の | は区切らない。"
  (let* ((s (string-trim line)) (len (length s)) (i 0)
         cells cur in-code)
    (when (and (> len 0) (eq (aref s 0) ?|)) (setq i 1))
    (while (< i len)
      (let ((c (aref s i)))
        (cond ((and (eq c ?\\) (< (1+ i) len) (eq (aref s (1+ i)) ?|))
               (push "|" cur) (setq i (1+ i)))
              ((eq c ?`) (setq in-code (not in-code)) (push "`" cur))
              ((and (eq c ?|) (not in-code))
               (push (string-trim (apply #'concat (nreverse cur))) cells)
               (setq cur nil))
              (t (push (string c) cur))))
      (setq i (1+ i)))
    (when cur
      (let ((x (string-trim (apply #'concat (nreverse cur)))))
        (unless (string-empty-p x) (push x cells))))
    (nreverse cells)))

(defun my/md-table--sep-row-p (cells)
  (and cells (cl-every (lambda (c) (string-match-p "\\`:?-+:?\\'" c)) cells)))

(defun my/md-table--align (cell)
  (cond ((string-match-p "\\`:-*:\\'" cell) 'center)
        ((string-match-p ":\\'" cell) 'right)
        (t 'left)))

(defun my/md-table--wrap (str width)
  "STR を表示幅 WIDTH で折り返した文字列のリストにする（空白優先、無ければ文字単位）。"
  (if (<= (string-width str) width)
      (list str)
    (let (lines (cur "") (curw 0) (last-sp nil))
      (dolist (ch (string-to-list str))
        (let ((cw (char-width ch)))
          (when (> (+ curw cw) width)
            (if (and last-sp (> last-sp 0))
                (progn (push (string-trim-right (substring cur 0 last-sp)) lines)
                       (setq cur (string-trim-left (substring cur last-sp))))
              (push cur lines)
              (setq cur ""))
            (setq curw (string-width cur) last-sp nil))
          (setq cur (concat cur (string ch)) curw (+ curw cw))
          (when (eq ch ?\s) (setq last-sp (length cur)))))
      (when (> (length cur) 0) (push cur lines))
      (nreverse lines))))

(defun my/md-table--pad (s width align)
  (let ((pad (max 0 (- width (string-width s)))))
    (pcase align
      ('right  (concat (make-string pad ?\s) s))
      ('center (concat (make-string (/ pad 2) ?\s) s
                       (make-string (- pad (/ pad 2)) ?\s)))
      (_       (concat s (make-string pad ?\s))))))

(defun my/md-table--row-string (cells widths aligns &optional face)
  "CELLS を各列幅で折り返し、複数行の罫線付き文字列を返す。"
  (let* ((wrapped (cl-mapcar (lambda (c w) (my/md-table--wrap c w)) cells widths))
         (height (apply #'max 1 (mapcar #'length wrapped)))
         (bar (propertize "│" 'face 'shadow)))
    (mapconcat
     (lambda (i)
       (concat bar
               (mapconcat
                (lambda (x)
                  (let* ((lines (nth 0 x)) (w (nth 1 x)) (a (nth 2 x))
                         (txt (concat " " (my/md-table--pad (or (nth i lines) "") w a) " ")))
                    (if face (propertize txt 'face face) txt)))
                (cl-mapcar #'list wrapped widths aligns)
                bar)
               bar))
     (number-sequence 0 (1- height))
     "\n")))

(defun my/md-table--border (widths left mid right)
  (propertize (concat left
                      (mapconcat (lambda (w) (make-string (+ w 2) ?─)) widths mid)
                      right)
              'face 'shadow))

(defun my/md-table--render-block (bs be avail)
  "BS..BE（行頭〜最終行末）の表を overlay で描画する。表でなければ nil。"
  (let* ((lines (split-string (buffer-substring-no-properties bs be) "\n"))
         (rows (mapcar #'my/md-table--split lines))
         (sep-idx (cl-position-if #'my/md-table--sep-row-p rows)))
    (when (and sep-idx (> sep-idx 0) (>= (length rows) 2))
      (let* ((ncol (apply #'max (mapcar #'length rows)))
             (norm (mapcar (lambda (r) (append r (make-list (- ncol (length r)) ""))) rows))
             (aligns (mapcar #'my/md-table--align (nth sep-idx norm)))
             (widths (cl-loop for j below ncol
                              collect (max 3 (cl-loop for r in norm for i from 0
                                                      unless (= i sep-idx)
                                                      maximize (string-width (nth j r))))))
             (overhead (+ 1 (* 3 ncol)))
             (min-w 8))
        ;; 幅に収まるまで最も広い列を削る（削った分はセル内で折り返す）
        (while (and (> (+ overhead (apply #'+ widths)) avail)
                    (> (apply #'max widths) min-w))
          (let ((m (apply #'max widths)))
            (setq widths (let (done)
                           (mapcar (lambda (w) (if (and (not done) (= w m))
                                                   (progn (setq done t) (1- w))
                                                 w))
                                   widths)))))
        (let* ((strs (cl-loop for r in norm for i from 0
                              collect (cond ((= i sep-idx)
                                             (my/md-table--border widths "├" "┼" "┤"))
                                            ((< i sep-idx)
                                             (my/md-table--row-string r widths aligns 'bold))
                                            (t (my/md-table--row-string r widths aligns)))))
               ;; どれかの行が複数行に折り返したら、本文の行間にも区切り線を入れる
               (multi (cl-some (lambda (s) (string-match-p "\n" s)) strs))
               (n (length strs)))
          (save-excursion
            (goto-char bs)
            (cl-loop for str in strs for i from 0
                     do (let* ((lb (line-beginning-position)) (le (line-end-position))
                               (ov (make-overlay lb le nil t nil)))
                          (overlay-put ov 'my-md-table t)
                          (overlay-put ov 'evaporate t)
                          (overlay-put ov 'display str)
                          (when (= i 0)
                            (overlay-put ov 'before-string
                                         (concat (my/md-table--border widths "┌" "┬" "┐") "\n")))
                          (cond ((= i (1- n))
                                 (overlay-put ov 'after-string
                                              (concat "\n" (my/md-table--border widths "└" "┴" "┘"))))
                                ((and multi (> i sep-idx))
                                 (overlay-put ov 'after-string
                                              (concat "\n" (my/md-table--border widths "├" "┼" "┤")))))
                          (forward-line 1)))))
        t))))

(defun my/md-table--row-p ()
  (and (looking-at-p "[ \t]*|")
       (not (and (fboundp 'markdown-code-block-at-point-p)
                 (markdown-code-block-at-point-p)))))

(defun my/md-table-refresh (&rest _)
  "表示範囲内の表を描画し直す。カーソルがある表は生のまま。"
  (when my/md-table-mode
    (let* ((win (or (get-buffer-window (current-buffer)) (selected-window)))
           (avail (max 20 (- (window-body-width win) (line-number-display-width) 3)))
           (pt (point))
           (beg (save-excursion (goto-char (window-start win)) (forward-line -40) (point)))
           (end (save-excursion (goto-char (min (point-max) (+ (window-end win t) 1)))
                                (forward-line 40) (point))))
      (save-restriction
        (widen)
        (remove-overlays beg end 'my-md-table t)
        (save-excursion
          (goto-char beg)
          (while (< (point) end)
            (if (my/md-table--row-p)
                (let ((bs (line-beginning-position)))
                  (while (and (not (eobp)) (my/md-table--row-p)) (forward-line 1))
                  (let ((be (save-excursion (skip-chars-backward "\n") (point))))
                    (unless (<= bs pt (1+ be))
                      (my/md-table--render-block bs be avail))))
              (forward-line 1))))))))

(define-minor-mode my/md-table-mode
  "Markdown のテーブルを罫線表示にする。"
  :lighter " Tbl"
  (if my/md-table-mode
      (progn
        (add-hook 'post-command-hook #'my/md-table-refresh nil t)
        (add-hook 'window-scroll-functions #'my/md-table-refresh nil t)
        (add-hook 'window-configuration-change-hook #'my/md-table-refresh nil t)
        (my/md-table-refresh))
    (remove-hook 'post-command-hook #'my/md-table-refresh t)
    (remove-hook 'window-scroll-functions #'my/md-table-refresh t)
    (remove-hook 'window-configuration-change-hook #'my/md-table-refresh t)
    (remove-overlays (point-min) (point-max) 'my-md-table t)))

(with-eval-after-load 'markdown-mode
  (add-hook 'markdown-mode-hook #'my/md-table-mode)
  (define-key markdown-mode-map (kbd "C-c t") #'my/md-table-mode))

;; ============================================================
;; Obsidian まわりの自作コード（config/emacs/lisp/ に分割）
;;   my-obsidian          : ノート作成・frontmatter 検索・バックリンク（C-c o …）
;;   my-location-map      : 全ノートの location: を 1 枚の地図に表示（C-c o m）
;;   my-obsidian-calendar : デイリーノートのカレンダー（C-c o c）
;; ============================================================
;; init.el はこのリポジトリへのシンボリックリンクなので、実体の隣の lisp/ を読む（rebuild 不要）
(add-to-list 'load-path
             (expand-file-name "lisp" (file-name-directory (file-truename load-file-name))))
(require 'my-obsidian)
(require 'my-location-map)
(require 'my-obsidian-calendar)

;; ============================================================
;; sh-mode: .zsh を zsh 方言として関連付け（組み込み）
;; ============================================================
(use-package sh-script
  :ensure nil
  :mode ("\\.zsh\\'" . sh-mode)
  :hook (sh-mode . (lambda ()
                     (when (and buffer-file-name
                                (string-match "\\.zsh\\'" buffer-file-name))
                       (sh-set-shell "zsh" t nil)))))

;; ============================================================
;; fish-mode: Fish shell スクリプト
;; ============================================================
(use-package fish-mode
  :mode "\\.fish\\'")

;; ============================================================
;; cuda-mode: CUDA C/C++ (.cu / .cuh)
;; ============================================================
(use-package cuda-mode
  :mode (("\\.cu\\'"  . cuda-mode)
         ("\\.cuh\\'" . cuda-mode)))

;; ============================================================
;; cython-mode: Cython (.pyx / .pxd)
;; ============================================================
(use-package cython-mode
  :mode (("\\.pyx\\'" . cython-mode)
         ("\\.pxd\\'" . cython-mode)))

;; ============================================================
;; scss-mode: SCSS スタイルシート
;; ============================================================
(use-package scss-mode
  :mode "\\.scss\\'"
  :custom
  (scss-compile-at-save nil))

;; ============================================================
;; csv-mode: CSV ファイルの表示・編集
;; C-c C-a でカラム揃え、C-c C-u で元に戻す
;; ============================================================
(use-package csv-mode
  :mode "\\.csv\\'")

;; ============================================================
;; gnuplot-generic-mode: gnuplot スクリプトの簡易シンタックスハイライト
;; フル機能の gnuplot-mode パッケージは使わず、組み込みの define-generic-mode で
;; コメント・文字列・主要キーワードのみを軽量にハイライト
;; ============================================================
(define-generic-mode 'gnuplot-generic-mode
  '(?\#)
  '("plot" "splot" "set" "unset" "show" "using" "with" "title" "notitle"
    "index" "every" "smooth" "axes" "fit" "via" "print" "pause" "load"
    "call" "reset" "replot" "if" "else" "do" "for" "while" "exit" "quit"
    "undefine" "array" "stats" "eval" "system" "save")
  '(("\\_<\\(lines\\|points\\|linespoints\\|dots\\|impulses\\|steps\\|boxes\\|vectors\\|filledcurves\\|histograms\\)\\_>" . font-lock-type-face)
    ("\\_<\\(xlabel\\|ylabel\\|zlabel\\|xrange\\|yrange\\|zrange\\|terminal\\|output\\|style\\|grid\\|key\\|logscale\\|xtics\\|ytics\\|palette\\|linetype\\|lt\\|linecolor\\|lc\\|linewidth\\|lw\\|pointtype\\|pt\\|pointsize\\|ps\\)\\_>" . font-lock-builtin-face)
    ("\\_<\\(sin\\|cos\\|tan\\|exp\\|log\\|log10\\|sqrt\\|abs\\|floor\\|ceil\\|rand\\|int\\)\\_>" . font-lock-function-name-face))
  '("\\.gp\\'" "\\.gnuplot\\'" "\\.plt\\'" "\\.plot\\'")
  nil
  "gnuplot スクリプト用の簡易 major mode")

;; ============================================================
;; emacsclient: git コミット等の外部エディタ連携
;; ============================================================
;; C-x # (server-edit) 後にクライアントフレームを自動削除
(add-hook 'server-done-hook
          (lambda ()
            (let ((frame (selected-frame)))
              (when (and (frame-parameter frame 'client)
                         (> (length (frame-list)) 1))
                (delete-frame frame)))))

;; C-x k でサーバーバッファを閉じた場合も server-edit を呼んで git を解放
(defun my/server-edit-on-kill ()
  (when server-buffer-clients
    (server-edit)))
(add-hook 'kill-buffer-hook #'my/server-edit-on-kill)
