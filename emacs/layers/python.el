;;; python.el --- Python layer -*- lexical-binding: t; -*-

(require 'eglot)
(add-to-list 'eglot-server-programs '((python-mode python-ts-mode) . ("ty" "server")))
(add-hook 'python-mode-hook #'eglot-ensure)
(add-hook 'python-ts-mode-hook #'eglot-ensure)

(defun my-emacs-python-format ()
  "Format the current buffer with Ruff."
  (interactive)
  (my-emacs-format-with "ruff" "format" "--stdin-filename"
                        (or buffer-file-name "buffer.py") "-"))
(defun my-emacs-python-test ()
  "Run pytest in the current project environment."
  (interactive)
  (my-emacs-project-command "python -m pytest"))
(dolist (hook '(python-mode-hook python-ts-mode-hook))
  (add-hook hook
            (lambda ()
              (setq-local my-emacs-format-function #'my-emacs-python-format
                          my-emacs-test-function #'my-emacs-python-test))))

(provide 'my-emacs-python)
;;; python.el ends here
