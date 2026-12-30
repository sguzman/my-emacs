;;; rust.el --- Rust layer -*- lexical-binding: t; -*-

(autoload 'rust-mode "rust-mode" nil t)
(add-to-list 'auto-mode-alist '("\\.rs\\'" . rust-mode))
(add-hook 'rust-mode-hook #'eglot-ensure)

(provide 'my-emacs-rust)
;;; rust.el ends here
