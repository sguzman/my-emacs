;;; org.el --- Org notes and agenda -*- lexical-binding: t; -*-

(setq org-directory (expand-file-name "~/org/")
      org-default-notes-file (expand-file-name "inbox.org" org-directory)
      org-agenda-files (list org-directory))
(autoload 'org-agenda "org-agenda" nil t)
(autoload 'org-capture "org-capture" nil t)
(autoload 'org-store-link "org" nil t)

(defun my-emacs-org-capture ()
  "Capture a note, creating the Org directory if needed."
  (interactive)
  (make-directory org-directory t)
  (org-capture))

(defun my-emacs-org-agenda ()
  "Open the agenda, creating the Org directory if needed."
  (interactive)
  (make-directory org-directory t)
  (org-agenda nil "a"))

(my-emacs-leader-prefix "o" "Org")
(define-key my-emacs-leader-map (kbd "o a") #'my-emacs-org-agenda)
(define-key my-emacs-leader-map (kbd "o c") #'my-emacs-org-capture)
(define-key my-emacs-leader-map (kbd "o l") #'org-store-link)

(provide 'my-emacs-org)
;;; org.el ends here
