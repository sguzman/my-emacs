;;; diagnostics.el --- Diagnostics and code navigation -*- lexical-binding: t; -*-

(require 'flymake)
(require 'xref)

(my-emacs-leader-prefix "e" "Errors")
(define-key my-emacs-leader-map (kbd "e l") #'consult-flymake)
(define-key my-emacs-leader-map (kbd "e n") #'flymake-goto-next-error)
(define-key my-emacs-leader-map (kbd "e p") #'flymake-goto-prev-error)
(define-key my-emacs-leader-map (kbd "e b") #'flymake-show-buffer-diagnostics)
(define-key my-emacs-leader-map (kbd "e a") #'flymake-show-project-diagnostics)

(let ((goto (make-sparse-keymap "Go to")))
  (define-key my-emacs-leader-map (kbd "m g") goto)
  (define-key goto (kbd "d") #'xref-find-definitions)
  (define-key goto (kbd "r") #'xref-find-references)
  (define-key goto (kbd "b") #'xref-pop-marker-stack))

(autoload 'eglot-rename "eglot" nil t)
(autoload 'eglot-code-actions "eglot" nil t)
(define-key my-emacs-leader-map (kbd "m r") #'eglot-rename)
(define-key my-emacs-leader-map (kbd "m a") #'eglot-code-actions)

(defun my-emacs-lsp-format ()
  "Format through the active Eglot server."
  (interactive)
  (unless (bound-and-true-p eglot--managed-mode)
    (user-error "Eglot is not managing this buffer"))
  (eglot-format-buffer))

(defun my-emacs-register-web-server ()
  "Register a shared JavaScript and TypeScript language server."
  (require 'eglot)
  (add-to-list 'eglot-server-programs
               '(((js-mode :language-id "javascript")
                  (js-jsx-mode :language-id "javascriptreact")
                  (typescript-mode :language-id "typescript")
                  (my-emacs-tsx-mode :language-id "typescriptreact"))
                 . ("typescript-language-server" "--stdio"))))

(provide 'my-emacs-diagnostics)
;;; diagnostics.el ends here
