;;; git.el --- Git layer -*- lexical-binding: t; -*-

(require 'evil-collection)
(require 'diff-hl)
(evil-collection-init '(magit))
(global-diff-hl-mode 1)
(autoload 'magit-status "magit" nil t)
(let ((git (my-emacs-leader-prefix "g" "Git")))
  (define-key git (kbd "s") #'magit-status)
  (define-key git (kbd "b") #'magit-blame)
  (define-key git (kbd "d") #'magit-diff-unstaged)
  (define-key git (kbd "l") #'magit-log-current)
  (define-key git (kbd "w") #'magit-worktree))

(provide 'my-emacs-git)
;;; git.el ends here
