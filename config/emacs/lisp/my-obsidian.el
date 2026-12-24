;;; my-obsidian.el --- Obsidian vault の操作 (ノート作成・frontmatter 検索・バックリンク)  -*- lexical-binding: t; -*-

;; ============================================================
;; obsidian: Obsidian vault を Emacs から操作
;; ============================================================

;; 日本語曜日名を返す（TIME 省略時は現在時刻）
(defun my/japanese-weekday (&optional time)
  (nth (string-to-number (format-time-string "%u" time))
       '("" "月曜日" "火曜日" "水曜日" "木曜日" "金曜日" "土曜日" "日曜日")))

;; moment.js 形式 (YYYY/MM/DD/HH/mm) を実際の値に展開（TIME 省略時は現在時刻）
(defun my/obsidian-moment-expand (fmt &optional time)
  (let ((case-fold-search nil)
        (result fmt))
    (setq result (replace-regexp-in-string "YYYY" (format-time-string "%Y" time) result))
    (setq result (replace-regexp-in-string "MM"   (format-time-string "%m" time) result))
    (setq result (replace-regexp-in-string "DD"   (format-time-string "%d" time) result))
    (setq result (replace-regexp-in-string "HH"   (format-time-string "%H" time) result))
    (setq result (replace-regexp-in-string "mm"   (format-time-string "%M" time) result))
    result))

;; {{date:FORMAT}} を含む Obsidian テンプレートを展開してバッファに挿入（TIME 省略時は現在時刻）
(defun my/obsidian-apply-template (template-path title &optional time)
  (let ((content (with-temp-buffer
                   (insert-file-contents template-path)
                   (buffer-string))))
    (with-temp-buffer
      (insert content)
      (goto-char (point-min))
      (while (re-search-forward "{{date:\\([^}]+\\)}}" nil t)
        (replace-match (my/obsidian-moment-expand (match-string 1) time) t t))
      (setq content (buffer-string)))
    (setq content (replace-regexp-in-string "{{title}}" title content nil t))
    (setq content (replace-regexp-in-string "{{date}}"  (format-time-string "%Y-%m-%d" time) content nil t))
    (setq content (replace-regexp-in-string "{{time}}"  (format-time-string "%H:%M:%S" time) content nil t))
    (goto-char (point-min))
    (insert content)
    (save-buffer)))

;; base.md テンプレートをバッファ先頭に挿入する（C-c o i）
;; タイトルはファイル名（拡張子なし）、日時は現在時刻
(defun my/obsidian-insert-base-template ()
  (interactive)
  (let ((template-path (expand-file-name "base.md"
                                         (expand-file-name obsidian-templates-directory
                                                           obsidian-directory)))
        (title (file-name-sans-extension (buffer-name))))
    (save-excursion
      (goto-char (point-min))
      (my/obsidian-apply-template template-path title))))

;; 新規ノートを inbox に作成して base.md テンプレートを適用（C-c o n）
;; 同名ファイルが既存の場合はそのまま開く（テンプレート未適用）
(defun my/obsidian-new-note ()
  (interactive)
  (let* ((title    (read-string "Note title: "))
         (dir      (expand-file-name obsidian-inbox-directory
                                     (file-name-as-directory obsidian-directory)))
         (filepath (expand-file-name (concat title ".md") dir)))
    (make-directory dir t)
    (find-file filepath)
    (save-buffer)
    (when (zerop (buffer-size))
      (my/obsidian-apply-template
       (expand-file-name "base.md"
                         (expand-file-name obsidian-templates-directory obsidian-directory))
       title))))

;; ユニークノートを unique/ に作成して unique_base.md を適用（C-c o u）
;; ファイル名は YYYYMMDDHHmm 形式のタイムスタンプ（Obsidian コアプラグイン仕様）
;; 同タイムスタンプが既存の場合は -1, -2 … とサフィックスを付与
(defun my/obsidian-unique-note ()
  (interactive)
  (let* ((ts   (format-time-string "%Y%m%d%H%M"))
         (dir  (expand-file-name "unique"
                                 (file-name-as-directory obsidian-directory)))
         (path (expand-file-name (concat ts ".md") dir))
         (n    1))
    (while (file-exists-p path)
      (setq path (expand-file-name (format "%s-%d.md" ts n) dir))
      (cl-incf n))
    (make-directory dir t)
    (find-file path)
    (save-buffer)
    (when (zerop (buffer-size))
      (my/obsidian-apply-template
       (expand-file-name "unique_base.md"
                         (expand-file-name obsidian-templates-directory obsidian-directory))
       (file-name-sans-extension (file-name-nondirectory path))))))


;; obsidian GUIで開く

;; 指定日の Obsidian デイリーノートパスを返す（存在しなければ nil）
(defun my/obsidian-note-path-for-date (month day year)
  (let* ((time     (encode-time 0 0 12 day month year))
         (weekday  (my/japanese-weekday time))
         (filename (format "%d_%02d_%d(%s).md" year month day weekday))
         (path     (expand-file-name filename
                                     (expand-file-name obsidian-daily-notes-directory
                                                       obsidian-directory))))
    (when (file-exists-p path) path)))

;; ノートのタスク状態: 'pending (未完了あり) / 'done (全完了) / 'none (タスクなし)
(defun my/obsidian-note-task-status (path)
  (with-temp-buffer
    (insert-file-contents path)
    (let ((pending (count-matches "- \\[ \\]" (point-min) (point-max)))
          (done    (count-matches "- \\[x\\]" (point-min) (point-max))))
      (cond ((= (+ pending done) 0) 'none)
            ((= pending 0)          'done)
            (t                      'pending)))))

;; 指定日のデイリーノートを作成して開く（テンプレート展開付き）
;; ファイル名例: 2026_04_3(金曜日).md
(defun my/obsidian-daily-note-for-date (month day year)
  (let* ((time     (encode-time 0 0 12 day month year))
         (weekday  (my/japanese-weekday time))
         (title    (format "%d_%02d_%d(%s)" year month day weekday))
         (dir      (expand-file-name obsidian-daily-notes-directory
                                     (file-name-as-directory obsidian-directory)))
         (filepath (expand-file-name (concat title ".md") dir)))
    (make-directory dir t)
    (find-file filepath)
    (save-buffer)
    (when (eq (buffer-size) 0)
      (my/obsidian-apply-template
       (expand-file-name "daily_base.md"
                         (expand-file-name obsidian-templates-directory obsidian-directory))
       title time))))

;; 今日のデイリーノートを開く（C-c o d）
(defun my/obsidian-daily-note ()
  (interactive)
  (let* ((now   (current-time))
         (month (string-to-number (format-time-string "%m" now)))
         (day   (string-to-number (format-time-string "%d" now)))
         (year  (string-to-number (format-time-string "%Y" now))))
    (my/obsidian-daily-note-for-date month day year)))

;; ── Frontmatter検索 (C-c o F) ─────────────────────────────────────────────

(defvar my/obsidian--fm-cache nil)

(defvar my/obsidian--file-fm-table (make-hash-table :test 'equal)
  "rel-path -> (mtime . frontmatter-hashtable) の永続キャッシュ。
yaml-parse-string は1ファイルあたり数十〜百msかかり vault 全体(1000+
ファイル)のフルスキャンは数十秒に及ぶため、mtime が変わっていない
ファイルは再解析せず使い回す。")

(defconst my/obsidian--fm-cache-file
  (expand-file-name "obsidian-fm-cache.el" user-emacs-directory)
  "my/obsidian--file-fm-table の永続化先。")

(defun my/obsidian--load-file-fm-table ()
  (when (file-readable-p my/obsidian--fm-cache-file)
    (condition-case err
        (with-temp-buffer
          (insert-file-contents my/obsidian--fm-cache-file)
          (setq my/obsidian--file-fm-table (read (current-buffer))))
      (error (message "obsidian FM cache load error: %s" (error-message-string err))))))

(defun my/obsidian--save-file-fm-table ()
  (with-temp-file my/obsidian--fm-cache-file
    (prin1 my/obsidian--file-fm-table (current-buffer))))

(defun my/obsidian--build-fm-cache ()
  "全 vault ファイルの YAML frontmatter をスキャンしてキャッシュを構築する。
mtime が前回と同じファイルは再解析せず my/obsidian--file-fm-table の
値を使い回す差分更新。{ field-name-string -> { value-string ->
[rel-path ...] } } を my/obsidian--fm-cache に設定する。"
  (when (zerop (hash-table-count my/obsidian--file-fm-table))
    (my/obsidian--load-file-fm-table))
  (let* ((vault-dir (expand-file-name obsidian-directory))
         (seen  (make-hash-table :test 'equal))
         (total 0) (parsed 0) (reused 0))
    (dolist (abs-path (directory-files-recursively
                        vault-dir "\\.md\\'" nil
                        (lambda (dir) (not (string-prefix-p "." (file-name-nondirectory (directory-file-name dir)))))))
      (cl-incf total)
      (when (file-readable-p abs-path)
        (let* ((rel   (file-relative-name abs-path vault-dir))
               (mtime (float-time (file-attribute-modification-time (file-attributes abs-path))))
               (cached (gethash rel my/obsidian--file-fm-table)))
          (puthash rel t seen)
          (if (and cached (= (car cached) mtime))
              (cl-incf reused)
            (let* ((snippet (with-temp-buffer
                              (insert-file-contents abs-path)
                              (buffer-string)))
                   (fm (condition-case err
                           (obsidian-find-yaml-front-matter-in-string snippet)
                         (error (message "obsidian FM: parse error %s: %s" abs-path err) nil))))
              (when (hash-table-p fm)
                (cl-incf parsed))
              (puthash rel (cons mtime fm) my/obsidian--file-fm-table))))))
    ;; vault から削除されたファイルのエントリを除去
    (let (stale)
      (maphash (lambda (rel _) (unless (gethash rel seen) (push rel stale)))
               my/obsidian--file-fm-table)
      (dolist (rel stale) (remhash rel my/obsidian--file-fm-table)))
    (my/obsidian--save-file-fm-table)
    ;; file-fm-table から逆引きインデックスを再構築
    (let ((result (make-hash-table :test 'equal)))
      (maphash
       (lambda (rel cached)
         (let ((fm (cdr cached)))
           (when (hash-table-p fm)
             (maphash
              (lambda (field raw-val)
                (let* ((field-str (format "%s" field))
                       (fh   (or (gethash field-str result)
                                 (let ((h (make-hash-table :test 'equal)))
                                   (puthash field-str h result) h)))
                       (vals (cond
                              ((vectorp raw-val) (append raw-val nil))
                              ((listp   raw-val)  raw-val)
                              (t                  (list (format "%s" raw-val))))))
                  (dolist (v vals)
                    (let* ((vs    (format "%s" v))
                           (files (or (gethash vs fh) [])))
                      (puthash vs (vconcat files (vector rel)) fh)))))
              fm))))
       my/obsidian--file-fm-table)
      (setq my/obsidian--fm-cache result))
    (message "obsidian FM cache: %d fields (%d parsed, %d reused, %d total)"
             (hash-table-count my/obsidian--fm-cache) parsed reused total)))

(defun my/obsidian-frontmatter-search (rebuild)
  "YAML frontmatter フィールド→値で絞り込んでファイルを開く。
prefix arg REBUILD でキャッシュを強制再構築。tags フィールドは階層展開。"
  (interactive "P")
  (when (or rebuild (null my/obsidian--fm-cache))
    (my/obsidian--build-fm-cache))
  (let* ((fields (sort (hash-table-keys my/obsidian--fm-cache) #'string<))
         (field  (completing-read "Field: " fields nil t))
         (val-ht (gethash field my/obsidian--fm-cache))
         (values (sort (hash-table-keys val-ht) #'string<))
         (value  (completing-read (format "[%s] Value: " field) values nil t))
         (files  (append (gethash value val-ht) nil)))
    (when (equal field "tags")
      (let ((prefix (concat value "/")))
        (maphash (lambda (tag tag-files)
                   (when (string-prefix-p prefix tag)
                     (setq files (append files (append tag-files nil)))))
                 val-ht)))
    (setq files (seq-uniq files #'equal))
    (if (null files)
        (message "No files found for %s=%s" field value)
      (let ((chosen (if (= (length files) 1)
                        (car files)
                      (completing-read
                       (format "[%s:%s] (%d files): " field value (length files))
                       (sort files #'string<) nil t))))
        (obsidian-find-point-in-file chosen 0)))))

;; ── 階層タグ検索 (C-c o T を置き換え) ────────────────────────────────────

(defun my/obsidian-tag-search ()
  "タグ選択でファイルを開く。親タグ選択時は子タグ(parent/child)も展開。
FM キャッシュを使用するため obsidian-vault-cache の初期化タイミングに依存しない。"
  (interactive)
  (when (null my/obsidian--fm-cache)
    (my/obsidian--build-fm-cache))
  (let* ((tag-ht  (or (gethash "tags" my/obsidian--fm-cache)
                       (make-hash-table :test 'equal)))
         (all-tags (sort (hash-table-keys tag-ht) #'string<))
         (selected (completing-read "Tag: " all-tags nil t))
         (prefix   (concat selected "/"))
         (files    (append (gethash selected tag-ht) nil)))
    (maphash (lambda (tag tag-files)
               (when (string-prefix-p prefix tag)
                 (setq files (append files (append tag-files nil)))))
             tag-ht)
    (setq files (seq-uniq files #'equal))
    (if (null files)
        (message "No files tagged: %s" selected)
      (let ((chosen (if (= (length files) 1)
                        (car files)
                      (completing-read
                       (format "[%s] (%d files): " selected (length files))
                       (sort files #'string<) nil t))))
        (obsidian-find-point-in-file chosen 0)))))

;; ── RET でリンク追跡 ───────────────────────────────────────────────────────

(defun my/obsidian-follow-or-newline ()
  "[[WikiLink]] や [md](link) の上では obsidian-follow-link-at-point を呼ぶ。
それ以外は通常の markdown-enter-key にフォールスルー。"
  (interactive)
  (if (or (markdown-wiki-link-p) (markdown-link-p))
      (obsidian-follow-link-at-point)
    (call-interactively #'markdown-enter-key)))

;; ── バックリンク (Obsidian 仕様準拠) ─────────────────────────────────────

;; Obsidian の wikilink 解決規則:
;;   [[hello]]            → vault 内の hello.md（ディレクトリ不問）
;;   [[hello.md]]         → 同上（拡張子あり）
;;   [[subdir/hello]]     → vault 相対パスで一致
;; vault cache 構築タイミングによってリンクが絶対パスに解決されない場合があるため
;; ベースファイル名・拡張子省略・相対パスの3パターンをすべて照合する。

(defun my/obsidian--link-resolves-to-p (link targ)
  "LINK（vault cache 保存値）が TARG（絶対パス）を指すか確認する。"
  (let* ((vault     (expand-file-name obsidian-directory))
         (targ-base (file-name-nondirectory targ))
         (targ-rel  (file-relative-name targ vault)))
    (or
     ;; 解決済み: 絶対パスが一致
     (equal link targ)
     ;; 未解決: ベースファイル名のみ "hello.md"
     (equal link targ-base)
     ;; 拡張子省略 "hello"
     (equal link (file-name-sans-extension targ-base))
     ;; vault 相対パス（拡張子あり・なし両対応）
     (equal (file-name-sans-extension link)
            (file-name-sans-extension targ-rel)))))

(defun my/obsidian-backlinks (&optional file)
  "Obsidian 仕様のリンク解決で FILE へのバックリンクを返す。
[[hello]] は vault 内の hello.md にマッチする（ディレクトリ不問）。"
  (let* ((targ (or file (buffer-file-name)))
         (resp (make-hash-table :test 'equal)))
    (maphash
     (lambda (host meta)
       (when-let* ((lmap (gethash 'links meta)))
         (maphash
          (lambda (link info)
            (when (my/obsidian--link-resolves-to-p link targ)
              (puthash host info resp)))
          lmap)))
     obsidian-vault-cache)
    resp))

(defun my/obsidian-backlink-jump (&optional file)
  "バックリンクを選択して該当ファイルに移動する。
obsidian-backlink-jump の上位互換: ファイル名のみの [[wikilink]] も解決する。"
  (interactive)
  (let ((linkmap (my/obsidian-backlinks file)))
    (if (> (length (hash-table-keys linkmap)) 0)
        (let ((choice (obsidian--backlinks-completion-fn linkmap)))
          (find-file (obsidian-expand-file-name choice)))
      (message "No backlinks found."))))

;; ──────────────────────────────────────────────────────────────────────────

;; ── 保存時に YAML frontmatter の updated フィールドを更新 ──────────────────

(defun my/obsidian-update-frontmatter-date ()
  "YAML frontmatter の updated: フィールドを今日の日付 (yyyy-mm-dd) に書き換える。
frontmatter がなければ何もしない。updated フィールドがなければ created: の直後に挿入する。"
  (when (and (bound-and-true-p obsidian-mode)
             (buffer-file-name)
             (string-match-p "\\.md\\'" (buffer-file-name)))
    (let ((today (format-time-string "%Y-%m-%d")))
      (save-excursion
        (goto-char (point-min))
        (when (looking-at "---[ \t]*\n")
          (goto-char (match-end 0))
          (let* ((fm-start (point-min))
                 (fm-end   (and (re-search-forward "^---[ \t]*$" nil t)
                                (point))))
            (when fm-end
              (goto-char fm-start)
              (if (re-search-forward "^updated:.*$" fm-end t)
                  ;; 既存の updated: を上書き
                  (replace-match (concat "updated: " today))
                ;; なければ frontmatter 末尾の --- 直前に挿入
                (goto-char fm-end)
                (beginning-of-line)
                (insert "updated: " today "\n")))))))))

(add-hook 'before-save-hook #'my/obsidian-update-frontmatter-date)

(use-package obsidian
  :demand t
  :custom
  (obsidian-directory             "~/.obsidian/")
  (obsidian-daily-notes-directory "daily")
  (obsidian-templates-directory   "template")
  (obsidian-daily-note-template   "daily_base.md")
  (obsidian-inbox-directory       "default")
  :config
  (global-obsidian-mode t)
  :bind (("C-c o d" . my/obsidian-daily-note)
         ("C-c o c" . my/obsidian-calendar)
         ("C-c o i" . my/obsidian-insert-base-template)
         ("C-c o n" . my/obsidian-new-note)
         ("C-c o u" . my/obsidian-unique-note)
         ("C-c o j" . obsidian-jump)
         ("C-c o T" . my/obsidian-tag-search)
         ("C-c o F" . my/obsidian-frontmatter-search)
         ("C-c o s" . obsidian-search)
         ("C-c o m" . my/location-show-all-map)
         (:map obsidian-mode-map
          ("C-c o b" . my/obsidian-backlink-jump)
          ("C-c o f" . obsidian-follow-link-at-point)
          ("RET"     . my/obsidian-follow-or-newline))))

(provide 'my-obsidian)
;;; my-obsidian.el ends here
