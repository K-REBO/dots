;;; early-init.el --- パッケージ読み込み前の設定  -*- lexical-binding: t; -*-

;; typst-ts-mode の autoloads が compile.el のマクロ define-compilation-mode を
;; 使うため、先に読み込んでおかないと起動時に
;; "Error loading autoloads: (void-function define-compilation-mode)" になる（約 40ms）
(require 'compile)

;;; early-init.el ends here
