;;; git.el --- Git layer -*- lexical-binding: t; -*-

(require 'evil-collection)
(require 'diff-hl)
(require 'diff-hl-flydiff)
(autoload 'diff-hl-show-hunk "diff-hl-show-hunk" nil t)
(evil-collection-init '(magit))
(global-diff-hl-mode 1)
(diff-hl-flydiff-mode 1)
(autoload 'magit-status "magit" nil t)
(let ((git (my-emacs-leader-prefix "g" "Git")))
  (define-key git (kbd "s") #'magit-status)
  (define-key git (kbd "b") #'magit-blame)
  (define-key git (kbd "d") #'magit-diff-unstaged)
  (define-key git (kbd "l") #'magit-log-current)
  (define-key git (kbd "w") #'magit-worktree)
  (define-key git (kbd "n") #'diff-hl-next-hunk)
  (define-key git (kbd "p") #'diff-hl-previous-hunk)
  (define-key git (kbd "h") #'diff-hl-show-hunk))

(provide 'my-emacs-git)
;;; git.el ends here
