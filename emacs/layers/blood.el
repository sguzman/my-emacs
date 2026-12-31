;;; blood.el --- Blood language layer -*- lexical-binding: t; -*-

(require 'cc-mode)
(define-derived-mode my-emacs-blood-mode c-mode "Blood"
  "Edit Blood files."
  (font-lock-add-keywords
   nil '(("\\_<\\(fn\\|let\\|mut\\|struct\\|enum\\|match\\|if\\|else\\|while\\|for\\|return\\|import\\|pub\\|prop\\|assumes\\|requires\\|ensures\\)\\_>" . font-lock-keyword-face))))
(add-to-list 'auto-mode-alist '("\\.blood\\'" . my-emacs-blood-mode))
(defun my-emacs-blood-test ()
  (interactive)
  (my-emacs-project-command "blood test"))
(add-hook 'my-emacs-blood-mode-hook
          (lambda () (setq-local my-emacs-test-function #'my-emacs-blood-test)))

(provide 'my-emacs-blood)
;;; blood.el ends here
