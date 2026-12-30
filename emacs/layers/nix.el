;;; nix.el --- Nix layer -*- lexical-binding: t; -*-

(autoload 'nix-mode "nix-mode" nil t)
(add-to-list 'auto-mode-alist '("\\.nix\\'" . nix-mode))

(provide 'my-emacs-nix)
;;; nix.el ends here
