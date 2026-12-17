;;; -*- coding: utf-8; lexical-binding: t; -*-


;;; 文字に関する設定 ================================================
;;;; 文字コードの初期値 ---------------------------------------------
(set-language-environment "UTF-8")
(prefer-coding-system 'utf-8-emacs-unix)

;;;; 非表示文字を表示する -------------------------------------------
(setopt global-whitespace-mode t        ;非表示文字を表示
        whitespace-style '(face         ;表示する非表示文字の種類
                           trailing
                           tabs
                           tab-mark
                           empty
                           newline
                           newline-mark))

;;; 1行に関する設定 =================================================
;;;; 1行の文字数 ----------------------------------------------------
(setopt fill-column 110)

;;;; 1行の文字数を越える位置にマーカーを表示 ------------------------
(setopt global-display-fill-column-indicator-mode t)

;;; 表示に関する設定 ================================================
;;;; 編集領域へ論理行数を表示 ---------------------------------------
(setopt display-line-numbers t
        display-line-numbers-width 4)

;;;; モードラインにカーソル位置を表示 -------------------------------
(setopt line-number-mode t
        column-number-mode t)

;;;; カーソルの現在行をハイライト表示 -------------------------------
(setopt global-hl-line-mode t)

;;;; 対応する括弧をハイライト表示 -----------------------------------
(setopt show-paren-mode t
        show-paren-style 'expression)   ;ブロック全体をハイライトする

;;; 編集用動作 ======================================================
;;;; C-h をバックスペースにする -------------------------------------
(define-key global-map (kbd "C-h") #'delete-backward-char)

;;;; インデントはタブでなくスペースで -------------------------------
(setopt indent-tabs-mode nil)

;;;; 1行ずつスクロールする ------------------------------------------
(setopt scroll-conservatively 101)

;;; ミニバッファ関連 ================================================
;;;; 候補表示にfido-vertical-modeを使う -----------------------------
(setopt fido-vertical-mode t)

;;;; yes/noの選択肢をy/nで選択できるようにする ----------------------
(setopt use-short-answers t)

;;; 自動生成ファイルを退避または作らないようにする===================
;;;; 退避先ディレクトリ ---------------------------------------------
(defvar generated-files-dir (expand-file-name "tmp" user-emacs-directory)
  "自動生成ファイルを放り込むディレクトリ")

;;;; 退避先ディレクトリの作成 ---------------------------------------
(unless (file-directory-p generated-files-dir) ;同名ディレクトリが有れば処理しない
  (when (file-exists-p generated-files-dir)    ;同名ファイルが有れば削除
    (delete-file generated-files-dir))
  (make-directory generated-files-dir t)) ;ディレクトリを作成

;;;; バックアップファイル(file~) ------------------------------------
;; バックアップファイルを特定ディレクトリに放り込むためのalist
(setopt backup-directory-alist `((".*" . ,generated-files-dir)))
;; バックアップを5世代分残すようにする
(setopt version-control t
        delete-old-versions t
        kept-new-versions 5)

;;;; ロックファイル(.#file) -----------------------------------------
(setopt create-lockfiles nil)          ;ロックファイルは作らない

;;;; オートセーブファイル(#file#) -----------------------------------
(setopt auto-save-default nil)          ;オートセーブファイルは作らない
;; ;; オートセーブファイルを作るなら以下
;; (setopt auto-save-file-name-transforms `((".*" ,generated-files-dir t))
;;         auto-save-timeout 30
;;         auto-save-interval 300)

;;;; オートセーブリスト(.saves-xxx) ---------------------------------
(setopt auto-save-list-file-prefix nil) ;オートセーブリストは作らない
;; ;; オートセーブリストを作るなら以下
;; (setopt auto-save-list-file-prefix (expand-file-name "saves-" generated-files-dir))

;;;; custom変数の自動保存ファイル -----------------------------------
(setopt custom-file (expand-file-name "custom.el" generated-files-dir))

;;;; 操作履歴 -------------------------------------------------------
(setopt savehist-mode t
        savehist-file (expand-file-name "history" generated-files-dir))

;;; outline-minor-mode ==============================================
;;;; tabやS-tabで表示モードを変えられるようにする -------------------
(setopt outline-minor-mode-cycle t)

;;;; out-line-minor-modeを起動するhook ------------------------------
(add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)

;;; dired ===========================================================
;;;; diredを2画面ファイラっぽい挙動にする ---------------------------
(setopt dired-dwim-target t)

;;; which-key =======================================================
(require 'which-key)
(setopt which-key-mode t)

;;; layered-mapマクロ ===============================================
;; key sequenceを階層的に設定する用のマクロ.
;; 使いたいキーがデフォルトと被るのが嫌なので、
;; これを使って"C-z"に簡易的な階層メニューを設定する.

;;;; 変数 -----------------------------------------------------------
(defvar layered-map-prefix "layer/"
  "layered-mapで作成されたkeymapに付される接頭辞.")

;;;; 補助関数 -------------------------------------------------------
(defun layered-map-symbol-name (layer)
  "レイヤーのシンボル名を返す."
  (concat layered-map-prefix (symbol-name layer)))

(defun layered-map-symbol (layer)
  "レイヤーのシンボルを返す."
  (if layer
      (intern (layered-map-symbol-name layer))
    'global-map))

(defun layered-map-sequence (key &optional parent)
  "レイヤーを呼び出すキーシークエンスを文字列で返す."
  (if parent
      (concat (plist-get (symbol-plist (layered-map-symbol parent)) :sequence) " " key)
    key))

(defun layered-map-keymap (layer)
  "レイヤーに登録されているキーマップを返す."
  (symbol-value (layered-map-id layer)))

;;;; 補助マクロ -----------------------------------------------------
(defmacro layered-map-make-layer (layer key &optional display-name parent)
  "レイヤーを作成する.
LAYERは作成するレイヤー名.
KEYはレイヤーを呼び出すキーシークエンス.
PARENTがnon-nilの時は、親レイヤーの呼び出しキーがKEYに前置される.
DISPLAY-NAMEはwhich-keyでの表示文字列."
  (let ((symbol (layered-map-symbol layer))
        (sequence (layered-map-sequence key parent)))
    (unless display-name
      (setq display-name (symbol-name layer)))
    `(progn
       (define-keymap :prefix (quote ,symbol))
       (setplist (quote ,symbol) '(:name ,(symbol-name layer)
                                   :sequence ,sequence
                                   :display-name ,display-name))
       (add-to-list 'which-key-replacement-alist
                    (quote ,(cons (cons sequence (symbol-name symbol))
                                  (cons sequence display-name))))
       (keymap-set ,(layered-map-symbol parent) ,key (quote ,symbol)))))

(defmacro layered-map-add-command (layer key func &optional display-name)
  "レイヤーにコマンドを登録する.
LAYERはコマンドを登録するレイヤー.
KEYはコマンドを呼び出すキーシークエンス. レイヤーの呼び出しキーが前置される.
FUNCは呼び出すコマンド.
DISPLAY-STRINGはwhich-keyでの表示文字列."
  (let ((sequence (layered-map-sequence key layer)))
    (if display-name
        `(progn
           (add-to-list 'which-key-replacement-alist
                        (quote ,(cons (cons sequence (symbol-name (eval func)))
                                      (cons sequence display-name))))
           (keymap-set ,(layered-map-symbol layer) ,key ,func))
      `(keymap-set ,(layered-map-symbol layer) ,key ,func))))

;;;; 本体 -----------------------------------------------------------
(defmacro layered-map-add-commands (layer &rest defs)
  "レイヤーにコマンドを連続して登録する.
LAYERはコマンドを登録するレイヤー.
DEFSは、`layered-map-add-command'に渡すkey、func、display-nameのリストを列挙できる."
  (declare (indent defun))
  `(progn
     ,@(mapcar (lambda (def)
                 `(layered-map-add-command ,layer ,(nth 0 def) ,(nth 1 def) ,(nth 2 def)))
               defs)))

(defmacro layered-map-define-layer (layer key &optional display-name parent &rest defs)
  "レイヤーを定義する.
LAYERは作成するレイヤー名.
KEYはレイヤーを呼び出すキーシークエンス.
PARENTがnon-nilの時は、親レイヤーの呼び出しキーがKEYに前置される.
PARENTがnilの時は、`global-map'に登録される.
DEFSは、`layered-map-add-command'に渡すkey、func、display-nameのリストを列挙できる."
  (declare (indent defun))
  `(progn
     ;; レイヤーを作成
     (layered-map-make-layer ,layer ,key ,display-name ,parent)
     ;; レイヤーにコマンドを登録
     (layered-map-add-commands ,layer ,@defs)))

;;;; トップメニューの作成 -------------------------------------------
(layered-map-define-layer top "C-z")

;;; package.el ======================================================
(package-initialize)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))
(add-to-list 'package-archive-priorities '("melpa" . 10))
(setopt package-install-upgrade-built-in t)

;;; package-install-adviceの適用 ====================================
;;;; package-install-advice -----------------------------------------
(defun package-install-advice (func &rest args)
  (unless (package-installed-p (car args))
    (condition-case err
        (apply func args)
      (error (progn (package-refresh-contents)
                    (apply func args))))))

;;;; package-installにpackage-isntall-adviceを適用する --------------
(advice-add #'package-install :around #'package-install-advice)

;;; org =============================================================
;;;; orgディレクトリ ------------------------------------------------
(setopt org-directory (expand-file-name "~/org/"))
(unless (file-directory-p org-directory)
  (when (file-exists-p org-directory)
    (delete-file org-directory))
  (make-directory org-directory t))

;;;; orgファイルを開いた時に折り畳んだ状態で表示 --------------------
;; (setopt org-startup-folded 'content)

;;;; 階層ごとにインデントして表示する -------------------------------
(setopt org-startup-indented t)

;;;; TODOの状態の種類 -----------------------------------------------
(setopt org-todo-keywords '((sequence
                             "TODO(t!)"   ;やるべきこと
                             "WAIT(w@)"   ;反応待ち
                             "SOMEDAY(s)" ;いつかやりたい
                             "|"
                             "DONE(d!)"   ;完了
                             "CANCEL(c@)" ;やめた
                             )))

;;;; 祝祭日を自分用に -----------------------------------------------
(setopt calendar-holidays nil
        diary-file (expand-file-name "diary" user-emacs-directory))

;;;; キャプチャメニュー ---------------------------------------------
(setopt org-capture-templates '(("m" "メモ"
                                 entry (file "capture.org")
                                 "* %?\n%T\n%i"
                                 :empty-lines-before 1)
                                ("t" "予定"
                                 entry (file "capture.org")
                                 "* TODO %?\n%^t\n%i"
                                 :empty-lines-before 1)))

;;;; アジェンダ -----------------------------------------------------
(setopt org-agenda-files `(,(expand-file-name "capture.org" org-directory))
        org-agenda-format-date "%F(%a)")

;;;; 挿入するコードブロックのテンプレート ---------------------------
(setopt org-structure-template-alist '(("c" . "center")
                                       ("cl" . "src common-lisp")
                                       ("C" . "comment")
                                       ("e" . "example")
                                       ("el" . "src emacs-lisp")
                                       ("en" . "src emacs-lisp :tangle no")
                                       ("E" . "export")
                                       ("Ea" . "export ascii")
                                       ("Eh" . "export html")
                                       ("El" . "export latex")
                                       ("q" . "quote")
                                       ("s" . "src")
                                       ("v" . "verse")))

;;;; エクスポート ---------------------------------------------------
(setopt org-export-default-language "ja"
        org-export-backends'(html
                             latex
                             odt))
(package-install 'htmlize)              ;htmlをエクスポートするのに必要

;;;; latex ----------------------------------------------------------
(setopt org-latex-compiler "lualatex")
(with-eval-after-load 'ox-latex
  (setopt org-latex-classes '(("article" ;通常
                               "\\documentclass[paper=a4,article]{jlreq}"
                               ("\\section{%s}" . "\\section*{%s}")
                               ("\\subsection{%s}" . "\\subsection*{%s}")
                               ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
                               ("\\paragraph{%s}" . "\\paragraph*{%s}")
                               ("\\subparagraph{%s}" . "\\subparagraph*{%s}"))
                              ("book" ;文庫
                               "\\documentclass[paper=a6,book,tate]{jlreq}"
                               ("\\part{%s}" . "\\part*{%s}")
                               ("\\section{%s}" . "\\section*{%s}")
                               ("\\subsection{%s}" . "\\subsection*{%s}")
                               ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
                               ("\\paragraph{%s}" . "\\paragraph*{%s}")
                               ("\\subparagraph{%s}" . "\\subparagraph*{%s}")))
          org-latex-default-class "article"))

;;;; キーバインド ---------------------------------------------------
(layered-map-define-layer org "o" nil top
  ("a" #'org-agenda)
  ("C" #'org-capture)
  ("l" #'org-store-link))

;;; org-pandoc ++++++++++++++++++++++++++++++++++++++++++++++++++++++
(package-install 'ox-pandoc)
(with-eval-after-load 'ox
  (require 'ox-pandoc))

;;; org-roam ++++++++++++++++++++++++++++++++++++++++++++++++++++++++
;;;; 設定 -----------------------------------------------------------
(package-install 'org-roam)

;; org-roamのディレクトリ -------------------------------------------
(setopt org-roam-directory (expand-file-name "roam" org-directory))
(setopt org-roam-dailies-directory "daily/")
(unless (file-directory-p org-roam-directory)
  (when (file-exists-p org-roam-directory)
    (delete-file org-roam-directory))
  (make-directory org-roam-directory t))

;; キャッシュの自動更新 ---------------------------------------------
(org-roam-db-autosync-mode)

;;;; キーバインド ---------------------------------------------------
(layered-map-add-commands org
  ("b" #'org-roam-buffer-toggle)
  ("c" #'org-roam-capture)
  ("d" #'org-roam-dailies-capture-today)
  ("f" #'org-roam-node-find)
  ("i" #'org-roam-node-insert))

;;; corfu/cape ++++++++++++++++++++++++++++++++++++++++++++++++++++++
;;;; 本体 -----------------------------------------------------------
(package-install 'corfu)
(package-install 'cape)
(setopt corfu-auto t
        corfu-cycle t
        corfu-quit-no-match t
        corfu-popupinfo-mode t
        global-corfu-mode t)
(keymap-set corfu-map "SPC" #'corfu-insert-separator)
(add-to-list 'completion-at-point-functions #'cape-dabbrev)
(add-to-list 'completion-at-point-functions #'cape-file)
(add-to-list 'completion-at-point-functions #'cape-keyword)

;;;; アイコン -------------------------------------------------------
(package-install 'kind-icon)
(setopt kind-icon-default-face 'corfu-default)
(add-to-list 'corfu-margin-formatters #'kind-icon-margin-formatter)

;;;; キーバインド ---------------------------------------------------
(layered-map-define-layer corfu/cape "c" nil top
  ("p" #'completion-at-point)
  ("t" #'complete-tag)
  ("d" #'cape-dabbrev)
  ("h" #'cape-history)
  ("f" #'cape-file)
  ("k" #'cape-keyword)
  ("s" #'cape-elisp-symbol)
  ("a" #'cape-abbrev)
  ("l" #'cape-line)
  ("w" #'cape-dict))

;;; marginalia ++++++++++++++++++++++++++++++++++++++++++++++++++++++
(package-install 'marginalia)
(setopt marginalia-mode t)

;;; switch-window +++++++++++++++++++++++++++++++++++++++++++++++++++
(package-install 'switch-window)
(setopt switch-window-shortcut-style 'quail
        switch-window-input-style 'minibuffer
        switch-window-threshold 2)
(keymap-set global-map "C-x o" #'switch-window)
(keymap-set global-map "C-x 0" #'switch-window-then-delete)
(keymap-set global-map "C-x 1" #'switch-window-then-maximize)
(keymap-set global-map "C-x 2" #'switch-window-then-split-below)
(keymap-set global-map "C-x 3" #'switch-window-then-split-right)
(keymap-set global-map "C-x 4 d" #'switch-window-then-dired)
(keymap-set global-map "C-x 4 f" #'switch-window-then-find-file)
(keymap-set global-map "C-x 4 k" #'switch-window-then-kill-buffer)
(keymap-set global-map "C-x 4 m" #'switch-window-then-compose-mail)
(keymap-set global-map "C-x 4 r" #'switch-window-then-find-file-read-only)
(keymap-set global-map "C-x 4 C-f" #'switch-window-then-find-file)
(keymap-set global-map "C-x 4 C-o" #'switch-window-then-display-buffer)

;;; popper ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
;;;; 設定 -----------------------------------------------------------
(package-install 'popper)
(setopt popper-reference-buffers '(messages-buffer-mode
                                   help-mode)
        popper-mode t
        popper-echo-mode t)

;;;; キーバインド ---------------------------------------------------
(layered-map-define-layer popper "p" nil top
  ("t" #'popper-toggle)
  ("c" #'popper-cycle)
  ("T" #'popper-toggle-type))

;;; blackout ++++++++++++++++++++++++++++++++++++++++++++++++++++++++
(package-install 'blackout)
(blackout 'eldoc-mode)
(blackout 'global-eldoc-mode)
(blackout 'whitespace-mode)
(blackout 'global-whitespace-mode)
(blackout 'which-key-mode)

;;; magit +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
;;;; 設定 -----------------------------------------------------------
(package-install 'magit)

;;;; キーバインド ---------------------------------------------------
(layered-map-define-layer magit "m" nil top
  ("d" #'magit-dispatch)
  ("i" #'magit-init)
  ("s" #'magit-status))

;;; sly +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
(package-install 'sly)
(setopt inferior-lisp-program "sbcl")

;;; nix +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
(package-install 'nix-mode)

;;; package-install-adviceの除外 ====================================
(advice-remove #'package-install #'package-install-advice)


;;; init.el ends here
