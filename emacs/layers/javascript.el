;;; javascript.el --- JavaScript layer -*- lexical-binding: t; -*-

(require 'eglot)
(autoload 'js-mode "js" nil t)
(autoload 'js-jsx-mode "js" nil t)
(my-emacs-register-web-server)
(add-to-list 'auto-mode-alist '("\\.\\(?:js\\|mjs\\|cjs\\)\\'" . js-mode))
(add-to-list 'auto-mode-alist '("\\.jsx\\'" . js-jsx-mode))
(dolist (hook '(js-mode-hook js-jsx-mode-hook))
  (add-hook hook #'eglot-ensure)
  (add-hook hook
            (lambda () (setq-local my-emacs-format-function #'my-emacs-lsp-format))))

(provide 'my-emacs-javascript)
;;; javascript.el ends here
