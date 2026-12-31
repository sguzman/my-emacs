;;; terminal.el --- Integrated terminal -*- lexical-binding: t; -*-

(setq vterm-shell (or (executable-find "fish") shell-file-name))
(autoload 'vterm "vterm" nil t)
(autoload 'vterm-other-window "vterm" nil t)
(my-emacs-leader-prefix "a" "Applications")
(define-key my-emacs-leader-map (kbd "a t") #'vterm)
(define-key my-emacs-leader-map (kbd "a v") #'vterm-other-window)

(provide 'my-emacs-terminal)
;;; terminal.el ends here
