;;; nix.el --- Nix layer -*- lexical-binding: t; -*-

(require 'eglot)
(autoload 'nix-mode "nix-mode" nil t)
(add-to-list 'auto-mode-alist '("\\.nix\\'" . nix-mode))
(add-to-list 'eglot-server-programs '(nix-mode . ("nib" "lsp")))
(add-hook 'nix-mode-hook #'eglot-ensure)

(defun my-emacs-nix-format ()
  "Format the current buffer with Alejandra."
  (interactive)
  (my-emacs-format-with "alejandra" "--quiet" "--"))
(add-hook 'nix-mode-hook
          (lambda () (setq-local my-emacs-format-function #'my-emacs-nix-format)))

(provide 'my-emacs-nix)
;;; nix.el ends here
