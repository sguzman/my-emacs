;;; ruby.el --- Ruby layer -*- lexical-binding: t; -*-

(require 'eglot)
(autoload 'ruby-mode "ruby-mode" nil t)
(add-to-list 'eglot-server-programs '(ruby-mode . ("ruby-lsp")))
(add-hook 'ruby-mode-hook #'eglot-ensure)
(defcustom my-emacs-ruby-test-command "bundle exec rake test"
  "Command used to run Ruby tests."
  :type 'string :group 'tools)
(defun my-emacs-ruby-test ()
  (interactive)
  (my-emacs-project-command my-emacs-ruby-test-command))
(add-hook 'ruby-mode-hook
          (lambda ()
            (setq-local my-emacs-format-function #'my-emacs-lsp-format
                        my-emacs-test-function #'my-emacs-ruby-test)))

(provide 'my-emacs-ruby)
;;; ruby.el ends here
