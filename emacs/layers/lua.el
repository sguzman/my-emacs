;;; lua.el --- Lua layer -*- lexical-binding: t; -*-

(require 'eglot)
(autoload 'lua-mode "lua-mode" nil t)
(add-to-list 'auto-mode-alist '("\\.lua\\'" . lua-mode))
(add-to-list 'eglot-server-programs
             '((lua-mode :language-id "lua") . ("lua-language-server")))
(add-hook 'lua-mode-hook #'eglot-ensure)
(add-hook 'lua-mode-hook
          (lambda () (setq-local my-emacs-format-function #'my-emacs-lsp-format)))

(provide 'my-emacs-lua)
;;; lua.el ends here
