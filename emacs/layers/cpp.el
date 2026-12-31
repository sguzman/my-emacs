;;; cpp.el --- C and C++ layer -*- lexical-binding: t; -*-

(require 'eglot)
;; Keep C's parent-mode match behind language-specific derived modes such as V.
(add-to-list 'eglot-server-programs '((c-mode c++-mode) . ("clangd")) t)
(dolist (hook '(c-mode-hook c++-mode-hook))
  (add-hook hook #'eglot-ensure)
  (add-hook hook
            (lambda () (setq-local my-emacs-format-function #'my-emacs-lsp-format))))

(provide 'my-emacs-cpp)
;;; cpp.el ends here
