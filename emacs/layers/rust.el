;;; rust.el --- Rust layer -*- lexical-binding: t; -*-

(require 'eglot)
(autoload 'rust-mode "rust-mode" nil t)
(add-to-list 'auto-mode-alist '("\\.rs\\'" . rust-mode))
(add-to-list 'eglot-server-programs '(rust-mode . ("rust-analyzer")))
(add-hook 'rust-mode-hook #'eglot-ensure)

(defun my-emacs-rust-format ()
  "Format the current buffer through the language server."
  (interactive)
  (unless (eglot-managed-p)
    (user-error "Eglot is not managing this buffer"))
  (eglot-format-buffer))
(defun my-emacs-rust-test ()
  "Run Cargo tests in the current project."
  (interactive)
  (my-emacs-project-command "cargo test"))
(add-hook 'rust-mode-hook
          (lambda ()
            (setq-local my-emacs-format-function #'my-emacs-rust-format
                        my-emacs-test-function #'my-emacs-rust-test)))

(provide 'my-emacs-rust)
;;; rust.el ends here
