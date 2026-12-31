;;; typescript.el --- TypeScript layer -*- lexical-binding: t; -*-

(require 'eglot)
(autoload 'typescript-mode "typescript-mode" nil t)
(define-derived-mode my-emacs-tsx-mode typescript-mode "TSX"
  "Edit TSX with TypeScript highlighting and the language server.")
(my-emacs-register-web-server)
(defun my-emacs-register-typescript-extensions ()
  "Keep the TSX association ahead of the typescript-mode defaults."
  (let ((ts '("\\.\\(?:ts\\|mts\\|cts\\)\\'" . typescript-mode))
        (tsx '("\\.tsx\\'" . my-emacs-tsx-mode)))
    (setq auto-mode-alist
          (cons tsx (cons ts (delete tsx (delete ts auto-mode-alist)))))))
(my-emacs-register-typescript-extensions)
(with-eval-after-load 'typescript-mode
  (my-emacs-register-typescript-extensions))
(dolist (hook '(typescript-mode-hook my-emacs-tsx-mode-hook))
  (add-hook hook #'eglot-ensure)
  (add-hook hook
            (lambda () (setq-local my-emacs-format-function #'my-emacs-lsp-format))))

(provide 'my-emacs-typescript)
;;; typescript.el ends here
