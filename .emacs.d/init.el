;;; init.el --- My Emacs Initialization/Customization file  -*- lexical-binding: t -*-

;;; Comments
;;; These settings are portable at unix based operating system then dont expect it works at windows base systems(32/64bits)

;; GNU | Melpa | NonGNU packages set config
(require 'package)

(setq package-archives
      '(("gnu" . "https://elpa.gnu.org/packages/")
        ("melpa" . "https://melpa.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")))

(package-initialize)

(unless package-archive-contents
  (package-refresh-contents))

(unless (package-installed-p 'use-package)
  (package-install 'use-package))

(require 'use-package)

(setq use-package-always-ensure t)

;; keep backups (file~), auto-saves (#file#) and lockfiles (.#file) out of my folders
(let ((backup-dir (expand-file-name "backups/" user-emacs-directory))
      (auto-save-dir (expand-file-name "auto-save/" user-emacs-directory)))
  (make-directory backup-dir t)
  (make-directory auto-save-dir t)
  (setq backup-directory-alist `(("." . ,backup-dir))
        auto-save-file-name-transforms `((".*" ,auto-save-dir t))
        lock-file-name-transforms `((".*" ,auto-save-dir t))))

;; C-k kills the newline too; selecting text doesn't overwrite the PRIMARY clipboard
(setq kill-whole-line t)
(setq select-active-regions nil)
(bind-key "C-d" 'dired)
;; C-c <letter> is reserved for the user; C-c C-<letter> belongs to major modes
(bind-key "C-c f" 'delete-file)
(bind-key "C-c r" 'revert-buffer)

;; window resize: C-c w n n n ... (keep pressing n/p/f/b after the first one)
(defvar-keymap my/window-resize-map
  :repeat t
  "n" #'enlarge-window
  "p" #'shrink-window
  "f" #'enlarge-window-horizontally
  "b" #'shrink-window-horizontally)
(keymap-global-set "C-c w" my/window-resize-map)
(repeat-mode 1)

;;theme
(use-package modus-themes
  :ensure t
  :demand t
  :init
  (setq modus-themes-to-toggle '(modus-vivendi)
        modus-themes-to-rotate '(modus-vivendi)
        modus-themes-mixed-fonts t
        modus-themes-variable-pitch-ui t
        modus-themes-italic-constructs t
        modus-themes-bold-constructs t
        modus-themes-completions '(t . (bold))
        modus-themes-prompts '(bold)
        modus-themes-common-palette-overrides nil
        modus-themes-headings
        '((agenda-structure . (variable-pitch light 2.2))
          (agenda-date . (variable-pitch regular 1.3))
          (t . (regular 1.15))))
  :config
  (modus-themes-load-theme 'modus-vivendi))

(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

;; my font IBM plex mono
(set-face-attribute 'default nil :family "IBM Plex Mono")
(set-face-attribute 'fixed-pitch nil :family "IBM Plex Mono")

;display hour/day at minibuffer m/d h:s
(setq display-time-day-and-date t)
(set-variable 'display-time-24hr-format t)
(set-variable 'display-time-string-forms
              '(month "/" day
                      " " 24-hours ":" minutes ;; ":" seconds
                      (if mail " Mail" "")))

(setq gud-gdb-command-name "cuda-gdb -i=mi")

;; cuda-gdb needs libcudadebugger.so.1, which Void's nvidia packages omit.
(let ((dir (expand-file-name "~/.local/lib/cudadbg"))
      (old (getenv "LD_LIBRARY_PATH")))
  (when (file-directory-p dir)
    (setenv "LD_LIBRARY_PATH"
            (if (member old '(nil "")) dir (concat dir ":" old)))))

(setq python-shell-interpreter "/home/shallow/.local/share/pipx/venvs/tlsp/bin/python"
      tilelang-auto-start-lsp t)

(let ((dir (expand-file-name "~/tilelang-mode")))
  (when (file-directory-p dir)
    (add-to-list 'load-path dir)
    (when (require 'tilelang-mode nil t)
      (add-hook 'python-mode-hook #'tilelang-maybe-enable)
      (add-hook 'python-ts-mode-hook #'tilelang-maybe-enable))))

;;my main settings of 'dired-' commands
(use-package dired
  :ensure nil
  :defer t
  :config
  (setq dired-auto-revert-buffer t    ; Revert on re-visiting
        ;; Better dired flags: `-l' is mandatory ,`-a' shows all files ,`-h
        ;; using a  human-readable sizes, and `-F' append filetype classifiers
        ;; to file names (for better highlighting)
        dired-listing-switches "-alhF"
        dired-ls-F-marks-symlinks t   ; -F marks links with @
        ;; allow prompts for simple recursive operations
        dired-recursive-copies 'always
        ;; auto-copy to other dired split window
        dired-dwim-target t)
  ;; unix system ls: `--group-directories-first' lists directories before files
  (when (or (memq system-type '(gnu gnu/linux))
            (string= (file-name-nondirectory insert-directory-program) "gls"))
    (setq dired-listing-switches
          (concat dired-listing-switches " --group-directories-first -v"))))

;; C-c c: compile/run the file I'm on (or the file at point in dired),
;; picking the compiler from the extension (.cu -> nvcc, .py -> python, ...)
(use-package dired-compile
  :ensure nil
  :load-path "lisp/dired-compile"
  :commands dired-compile
  :bind ("C-c c" . dired-compile))

(use-package ctrlf
  :bind ("C-f" . ctrlf-forward-default))

(use-package multiple-cursors
  :ensure t
  :bind (("C->" . mc/mark-next-like-this)
         ("C-<" . mc/mark-previous-like-this)
         ("C-c C-<" . mc/mark-all-like-this)))

;; improve performance of emacs (bidi settings live in early-init.el)
(setopt redisplay-skip-fontification-on-input t) ;;skip the redisplay fontify because it causes micro stutters at large buffer
(setopt read-process-output-max (* 4 1024 1024)) ;;the default of emacs is usually 64kb that is a lotta of conservative then im setting 4mb it reduces the numbers of emacs calls of read for system that emacs need to do
(setopt window-combination-resize t)

(display-time)
(blink-cursor-mode 0)

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

;removing 'delete-other-window' and adding winner-mode (C-x 1)
(winner-mode +1)

(defun toggle-delete-other-windows ()
  "Delete other windows, or restore them with `winner-undo' if only one is left."
  (interactive)
  (if (and winner-mode
           (equal (selected-window) (next-window)))
      (winner-undo)
    (delete-other-windows)))

(global-set-key (kbd "C-x 1") #'toggle-delete-other-windows)

(setq isearch-allow-motion t
      isearch-motion-changes-direction t)

(use-package cc-mode
  :ensure nil
  :config
  (setq c-default-style "k&r")

  (define-advice c-indent-new-comment-line
      (:after (&rest _) smart-extended-commands)
    (when (and
           (looking-at (rx (zero-or-more (not-char ?\n)) "/"))
           (not (looking-at (rx (zero-or-more (not-char ?\n)) "/*"))))
      (save-excursion
        (when (re-search-forward (rx "*/") (line-end-position) t)
          (forward-char -2)
          (newline)
          (indent-according-to-mode))))))

(defun c-or-c++-header ()
  "Sets either c-mode or c++-mode, whichever is appropriate."
  (interactive)
  (let ((c-file (concat (file-name-sans-extension
                         (buffer-file-name))
                        ".c")))
    (if (file-exists-p c-file)
        (c-mode)
      (c++-mode))))

(add-to-list 'auto-mode-alist '("\\.h\\'" . c-or-c++-header))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(cuda-mode helm lean4-mode magit modus-themes multiple-cursors
               rainbow-delimiters)))

(put 'dired-find-alternate-file 'disabled nil)
