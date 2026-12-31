;;; lean.el --- Lean 4 layer -*- lexical-binding: t; -*-

(require 'eglot)
(defvar my-emacs-lean-syntax-table
  (let ((table (make-syntax-table)))
    (modify-syntax-entry ?- ". 12" table)
    (modify-syntax-entry ?\n ">" table)
    table))

(define-derived-mode my-emacs-lean-mode prog-mode "Lean"
  "Edit Lean 4 files with Eglot."
  :syntax-table my-emacs-lean-syntax-table
  (setq-local comment-start "-- " comment-end ""
              font-lock-defaults
              '((("\\_<\\(theorem\\|lemma\\|def\\|example\\|axiom\\|inductive\\|structure\\|class\\|instance\\|namespace\\|section\\|end\\|import\\|open\\|where\\|by\\|let\\|have\\|show\\|from\\|match\\|with\\|fun\\|if\\|then\\|else\\)\\_>" . font-lock-keyword-face)))))
(add-to-list 'auto-mode-alist '("\\.lean\\'" . my-emacs-lean-mode))
(add-to-list 'eglot-server-programs '(my-emacs-lean-mode . ("lean" "--server")))
(add-hook 'my-emacs-lean-mode-hook #'eglot-ensure)

(provide 'my-emacs-lean)
;;; lean.el ends here
