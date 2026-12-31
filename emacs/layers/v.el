;;; v.el --- V language layer -*- lexical-binding: t; -*-

(require 'cc-mode)
(require 'eglot)
(define-derived-mode my-emacs-v-mode c-mode "V"
  "Edit V files with the V language server."
  (font-lock-add-keywords
   nil '(("\\_<\\(module\\|import\\|fn\\|mut\\|struct\\|enum\\|interface\\|pub\\|or\\|defer\\|go\\|match\\|select\\|const\\|type\\|map\\|chan\\)\\_>" . font-lock-keyword-face))))
(add-to-list 'auto-mode-alist '("\\.v\\'" . my-emacs-v-mode))
(add-to-list 'eglot-server-programs '((my-emacs-v-mode :language-id "v") . ("vls")))
(add-hook 'my-emacs-v-mode-hook #'eglot-ensure)
(defcustom my-emacs-v-test-command "v test ."
  "Command used to run V tests."
  :type 'string :group 'tools)
(defun my-emacs-v-test ()
  (interactive)
  (my-emacs-project-command my-emacs-v-test-command))
(add-hook 'my-emacs-v-mode-hook
          (lambda ()
            (setq-local my-emacs-test-function #'my-emacs-v-test)))

(provide 'my-emacs-v)
;;; v.el ends here
