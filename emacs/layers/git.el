;;; git.el --- Git layer -*- lexical-binding: t; -*-

(require 'evil-collection)
(evil-collection-init '(magit))
(autoload 'magit-status "magit" nil t)
(let ((git (my-emacs-leader-prefix "g" "Git")))
  (define-key git (kbd "s") #'magit-status))

(provide 'my-emacs-git)
;;; git.el ends here
