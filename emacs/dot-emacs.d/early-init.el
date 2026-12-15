;;; -*- coding: utf-8; lexical-binding: t; -*-


;;; このファイルについて ============================================
;; emacsのフレーム表示前に設定しておきたい設定を置いておく。

;;; ちらつき防止 ====================================================
;;;; フォント -------------------------------------------------------
(set-face-attribute 'default nil
                    :family "HackGen Console NF" :height 100)
(set-face-attribute 'fixed-pitch nil
                    :inherit 'default)

;;;; テーマ ---------------------------------------------------------
(setopt
 custom-enabled-themes '(modus-operandi-tinted)
 )

;;;; バー -----------------------------------------------------------
(setopt
 menu-bar-mode nil                      ;メニューバーを非表示
 tool-bar-mode nil                      ;ツールバーを非表示
 scroll-bar-mode 'right                 ;スクロールバーは右側
 )

;;; スタートアップメッセージを表示しない ============================
(setopt inhibit-startup-message t)


;;; early-init.el ends here
