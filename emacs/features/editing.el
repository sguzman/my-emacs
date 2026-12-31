;;; editing.el --- Editing commands -*- lexical-binding: t; -*-

(require 'expand-region)
(require 'multiple-cursors)
(require 'evil-surround)
(global-evil-surround-mode 1)

(my-emacs-leader-prefix "x" "Edit")
(define-key my-emacs-leader-map (kbd "x e") #'er/expand-region)
(define-key my-emacs-leader-map (kbd "x c") #'mc/mark-next-like-this)
(define-key my-emacs-leader-map (kbd "x a") #'mc/mark-all-like-this)

(provide 'my-emacs-editing)
;;; editing.el ends here
