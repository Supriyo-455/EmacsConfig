; ============================================================
;; EMACS CONFIG - SUPRIYO PAUL
;; ============================================================

;; --- 1. UI & Layout ---
(setq inhibit-startup-screen t)
(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode)   (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
(global-hl-line-mode 1)

;; 2-panel split on startup
(add-hook 'emacs-startup-hook
          (lambda ()
            (delete-other-windows)
            (if (fboundp 'split-window-right)
                (split-window-right)
              (split-window-horizontally))))

;; --- 2. Font & Colors ---
(set-face-attribute 'default nil :family "Consolas" :height 140)
(set-foreground-color "#A8C8A0")
(set-background-color "#0D1210")
(set-cursor-color     "#39FF14")

(custom-set-faces
 ;; Core
 '(default                      ((t (:foreground "#A8C8A0" :background "#0D1210"))))
 '(region                       ((t (:background "#1A3320"))))
 '(highlight                    ((t (:background "#111A10"))))
 '(fringe                       ((t (:background "#0D1210"))))
 '(minibuffer-prompt            ((t (:foreground "#39FF14" :weight bold))))
 ;; Syntax
 '(font-lock-comment-face       ((t (:foreground "#3A5C3A" :slant italic))))
 '(font-lock-string-face        ((t (:foreground "#5DBB63"))))
 '(font-lock-keyword-face       ((t (:foreground "#39FF14" :weight bold))))
 '(font-lock-function-name-face ((t (:foreground "#74C365"))))
 '(font-lock-variable-name-face ((t (:foreground "#8FBC8F"))))
 '(font-lock-type-face          ((t (:foreground "#00A550"))))
 '(font-lock-constant-face      ((t (:foreground "#00FF7F"))))
 ;; Mode line
 '(mode-line                    ((t (:foreground "#0D1210" :background "#39FF14"))))
 '(mode-line-inactive           ((t (:foreground "#3A5C3A" :background "#111A10"))))
 ;; Brackets
 '(show-paren-match             ((t (:background "#1A5C1A" :foreground "#39FF14" :weight bold))))
 '(show-paren-mismatch          ((t (:background "#5C1A1A" :foreground "#FF4444" :weight bold))))
 ;; Compilation
 '(compilation-error            ((t (:foreground "#FF4444" :weight bold))))
 '(compilation-warning          ((t (:foreground "#FFA500" :weight bold))))
 '(compilation-note             ((t (:foreground "#39FF14"))))
 '(compilation-line-number      ((t (:foreground "#A8C8A0"))))
 '(compilation-column-number    ((t (:foreground "#A8C8A0"))))
 '(compilation-mode-line-exit   ((t (:foreground "#39FF14" :weight bold))))
 '(compilation-mode-line-fail   ((t (:foreground "#FF4444" :weight bold))))
 '(compilation-mode-line-run    ((t (:foreground "#FFA500" :weight bold)))))

;; --- 3. Bracket Matching ---
(show-paren-mode 1)
(setq show-paren-delay 0)

;; --- 4. C++ Style ---
(setq c-default-style "linux")
(setq-default c-basic-offset 4)
(setq-default indent-tabs-mode nil)

(add-hook 'c-mode-common-hook
  (lambda ()
    (c-set-offset 'case-label 4)
    (c-set-offset 'statement-case-intro 4)))

;; --- 5. Editing Behavior ---
(cua-mode 1)                                    ;; Ctrl+C Ctrl+V Ctrl+Z
(setq truncate-lines nil)                       ;; wrap long lines
(setq word-wrap t)
(setq make-backup-files nil)                    ;; no ~ backup files
(setq auto-save-default nil)                    ;; no # autosave files
(global-set-key (kbd "RET") 'newline-and-indent);; auto indent on enter
(global-set-key (kbd "TAB") 'dabbrev-expand)    ;; tab to autocomplete

;; --- 6. Keybindings ---
(global-set-key (kbd "C-s")   'save-buffer)

(global-set-key (kbd "C-f")   'isearch-forward)
(global-set-key (kbd "C-S-f") 'isearch-backward)
(define-key isearch-mode-map (kbd "C-f") 'isearch-repeat-forward)
(define-key isearch-mode-map (kbd "C-S-f") 'isearch-repeat-backward)

(global-set-key (kbd "C-,")   'other-window)

(global-set-key (kbd "<f4>")  'next-error)
(global-set-key (kbd "S-<f4>")'previous-error)

(global-set-key (kbd "M-.") 
  (lambda () (interactive)
    (find-tag-other-window (find-tag-default))))
(global-set-key (kbd "M-,") 'pop-tag-mark)

;; --- 7. Auto Save ---
(defun full-auto-save ()
  (interactive)
  (save-excursion
    (dolist (buf (buffer-list))
      (set-buffer buf)
      (when (and (buffer-file-name) (buffer-modified-p))
        (basic-save-buffer)))))
(add-hook 'auto-save-hook 'full-auto-save)
(setq auto-save-timeout 30)
(setq auto-save-interval 200)

;; --- 8. Auto Format on Save (C/C++ only) ---
(defun indent-buffer ()
  (interactive)
  (indent-region (point-min) (point-max)))

(defun indent-buffer-if-code ()
  (when (member major-mode '(c-mode c++-mode))
    (indent-buffer)))

(add-hook 'before-save-hook 'indent-buffer-if-code)

;; --- 9. Custom Highlights ---
(defun setup-custom-highlights ()
  (font-lock-add-keywords nil
    '(("\\<\\(TODO\\):"      1 '(:foreground "#FF4444" :weight bold) t)
      ("\\<\\(NOTE\\):"      1 '(:foreground "#39FF14" :weight bold) t)
      ("\\<\\(IMPORTANT\\):" 1 '(:foreground "#FF69B4" :weight bold) t))))
(add-hook 'c-mode-common-hook 'setup-custom-highlights)

;; --- 10. Build System ---
(setq my-project-root nil)

(defun get-project-root ()
  (unless my-project-root
    (let ((dir default-directory))
      (while (and dir
                  (not (file-exists-p (concat dir "misc/build.bat")))
                  (not (equal dir (file-name-directory (directory-file-name dir)))))
        (setq dir (file-name-directory (directory-file-name dir))))
      (setq my-project-root dir)))
  my-project-root)

(global-set-key (kbd "<f1>") (lambda () (interactive)
  (let ((default-directory (get-project-root)))
    (compile "misc\\build.bat"))))
(global-set-key (kbd "<f2>") (lambda () (interactive)
  (let ((default-directory (get-project-root)))
    (compile "misc\\debug.bat"))))
(global-set-key (kbd "<f3>") (lambda () (interactive)
  (let ((default-directory (get-project-root)))
    (compile "misc\\run.bat"))))

;; ============================================================
;; UPGRADE BLOCK — Uncomment after upgrading to Emacs 29
;; Requires clangd installed on your system
;; ============================================================

;; (require 'package)
;; (setq package-user-dir (expand-file-name ".emacs_pkgs" default-directory))
;; (add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
;; (package-initialize)
;;
;; (unless (package-installed-p 'lsp-mode)
;;   (package-refresh-contents)
;;   (package-install 'lsp-mode))
;;
;; (with-eval-after-load 'lsp-mode
;;   (define-key lsp-mode-map (kbd "M-.") 'lsp-find-definition)
;;   (define-key lsp-mode-map (kbd "M-,") 'xref-pop-marker-stack))
;;
;; (add-hook 'c++-mode-hook #'lsp-deferred)
;; (add-hook 'c-mode-hook   #'lsp-deferred)
