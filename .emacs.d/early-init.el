;;; early-init.el --- evaluated before init.el -*- lexical-binding: t -*-

;; package.el is started manually in init.el (package-initialize)
(setq package-enable-at-startup nil)


(setq frame-resize-pixelwise t
      inhibit-splash-screen t
      inhibit-startup-screen t
      inhibit-startup-buffer-menu t
      inhibit-startup-echo-area-message user-login-name
      use-short-answers t
      ring-bell-function 'ignore
      ffap-machine-p-known 'reject)


(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

(setq mode-line-end-spaces nil)
(when (featurep 'ns)
  (push '(ns-transparent-titlebar . t) default-frame-alist)
  (push '(ns-appearance . dark) default-frame-alist))


(setq-default bidi-paragraph-direction 'left-to-right
              buffer-file-coding-system 'utf-8
              indent-tabs-mode nil
              indicate-buffer-boundaries '((bottom . left)))

(setq bidi-inhibit-bpa t)
(prefer-coding-system 'utf-8)


(setq show-paren-style 'expression
      show-paren-when-point-inside-paren t
      display-line-numbers-type 'relative)

(setq-default display-line-numbers-width 2
              display-line-numbers-widen t)

(show-paren-mode 1)
(global-display-line-numbers-mode 1)
