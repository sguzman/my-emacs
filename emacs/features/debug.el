;;; debug.el --- Debugger controls -*- lexical-binding: t; -*-

(require 'dape)
(setq dape-buffer-window-arrangement 'right)
(my-emacs-leader-prefix "d" "Debug")
(define-key my-emacs-leader-map (kbd "d d") #'dape)
(define-key my-emacs-leader-map (kbd "d b") #'dape-breakpoint-toggle)
(define-key my-emacs-leader-map (kbd "d n") #'dape-next)
(define-key my-emacs-leader-map (kbd "d s") #'dape-step-in)
(define-key my-emacs-leader-map (kbd "d c") #'dape-continue)
(define-key my-emacs-leader-map (kbd "d q") #'dape-quit)

(provide 'my-emacs-debug)
;;; debug.el ends here
