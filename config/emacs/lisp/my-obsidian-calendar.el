;;; my-obsidian-calendar.el --- Obsidian デイリーノートのカレンダー (calfw)  -*- lexical-binding: t; -*-

;; my-obsidian の関数と obsidian-directory を使うため、その後に読み込む
(require 'my-obsidian)

;; ============================================================
;; calfw: Obsidian デイリーノートカレンダー
;; ============================================================

;; calfw の (month day year) を YYYYMMDD 整数に変換して比較
(defun my/cfw-date-to-int (date)
  (+ (* (caddr date) 10000) (* (car date) 100) (cadr date)))

;; calfw データ関数: daily/ をスキャンしてノートマーカーを返す
(defun my/obsidian-cfw-data (begin end)
  (let (result
        (b (my/cfw-date-to-int begin))
        (e (my/cfw-date-to-int end))
        (dir (expand-file-name obsidian-daily-notes-directory obsidian-directory)))
    (when (file-directory-p dir)
      (dolist (file (directory-files dir nil "^[0-9].*\\.md$"))
        (when (string-match
               "^\\([0-9]\\{4\\}\\)_\\([0-9]\\{2\\}\\)_\\([0-9]+\\)(.+)\\.md$"
               file)
          (let* ((year  (string-to-number (match-string 1 file)))
                 (month (string-to-number (match-string 2 file)))
                 (day   (string-to-number (match-string 3 file)))
                 (n     (+ (* year 10000) (* month 100) day)))
            (when (and (>= n b) (<= n e))
              (let* ((path   (expand-file-name file dir))
                     (marker (pcase (my/obsidian-note-task-status path)
                               ('pending (propertize "◉" 'face '(:foreground "#ff6b6b" :weight bold)))
                               ('done    (propertize "◉" 'face '(:foreground "#a8ff60")))
                               (_        (propertize "◉" 'face '(:foreground "#82aaff"))))))
                (push (list (list month day year) marker) result)))))))
    result))

;; calfw v2 (haji-ali fork): cfw: → calfw- にプレフィックス変更
;; cursor-to-date は calfw--cursor-to-date (内部関数) を使用
(defun my/obsidian-calendar-open-or-create ()
  (interactive)
  (when-let* ((date  (get-text-property (point) 'cfw:date))
              (month (car   date))
              (day   (cadr  date))
              (year  (caddr date)))
    (let ((path (my/obsidian-note-path-for-date month day year)))
      (if path
          (find-file path)
        (my/obsidian-daily-note-for-date month day year)))))

;; Obsidian デイリーノートカレンダーを開く（C-c o c）
(defun my/obsidian-calendar ()
  (interactive)
  (calfw-open-calendar-buffer
   :date (calendar-current-date)
   :contents-sources
   (list (make-calfw-source
          :name  "Obsidian"
          :color "DodgerBlue"
          :data  #'my/obsidian-cfw-data))))

(use-package calfw
  :commands calfw-open-calendar-buffer
  :config
  ;; ターミナルモードで (face-background 'default) が nil になると
  ;; (append nil '(2)) → (2) となり color-rgb-to-hex を1引数で呼んでクラッシュする
  ;; どちらかの色が解決できない場合は非 nil の方を返すだけにする
  (advice-add 'calfw-composite-color :around
              (lambda (orig clr1 alpha clr2)
                (if (and clr1 clr2
                         (color-name-to-rgb clr1)
                         (color-name-to-rgb clr2))
                    (funcall orig clr1 alpha clr2)
                  (or clr1 clr2 "gray50"))))
  (define-key calfw-calendar-mode-map (kbd "RET")      #'my/obsidian-calendar-open-or-create)
  (define-key calfw-calendar-mode-map (kbd "<return>")  #'my/obsidian-calendar-open-or-create)
  (define-key calfw-calendar-mode-map (kbd "<mouse-1>") #'my/obsidian-calendar-open-or-create)
  ;; 文字移動キー(C-a/C-e/C-p/C-n/C-f/C-b)を日付ベースの移動に上書き
  (define-key calfw-calendar-mode-map (kbd "C-n") #'calfw-navi-next-week-command)
  (define-key calfw-calendar-mode-map (kbd "C-p") #'calfw-navi-previous-week-command)
  (define-key calfw-calendar-mode-map (kbd "C-a") #'calfw-navi-goto-week-begin-command)
  (define-key calfw-calendar-mode-map (kbd "C-e") #'calfw-navi-goto-week-end-command)
  (define-key calfw-calendar-mode-map (kbd "C-f") #'calfw-navi-next-day-command)
  (define-key calfw-calendar-mode-map (kbd "C-b") #'calfw-navi-previous-day-command))

(provide 'my-obsidian-calendar)
;;; my-obsidian-calendar.el ends here
