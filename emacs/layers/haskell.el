;;; haskell.el --- Haskell layer -*- lexical-binding: t; -*-

(require 'eglot)
(autoload 'haskell-mode "haskell-mode" nil t)
(add-to-list 'auto-mode-alist '("\\.hs\\'" . haskell-mode))
(add-to-list 'eglot-server-programs
             '(haskell-mode . ("haskell-language-server-wrapper" "--lsp")))
(add-hook 'haskell-mode-hook #'eglot-ensure)
(defcustom my-emacs-haskell-test-command "cabal test"
  "Command used to run Haskell tests."
  :type 'string :group 'tools)
(defun my-emacs-haskell-test ()
  (interactive)
  (my-emacs-project-command my-emacs-haskell-test-command))
(add-hook 'haskell-mode-hook
          (lambda ()
            (setq-local my-emacs-format-function #'my-emacs-lsp-format
                        my-emacs-test-function #'my-emacs-haskell-test)))

(provide 'my-emacs-haskell)
;;; haskell.el ends here
