;;; appearance.el --- Visual interface -*- lexical-binding: t; -*-

(require 'spaceline-config)
(require 'nerd-icons)
(require 'nerd-icons-dired)
(require 'button)
(require 'seq)
(require 'highlight-indent-guides)

(spaceline-spacemacs-theme)
(add-hook 'dired-mode-hook #'nerd-icons-dired-mode)
(setq highlight-indent-guides-method 'character
      highlight-indent-guides-auto-enabled t)
(defun my-emacs-enable-indent-guides ()
  "Enable graphical indentation guides in programming buffers."
  (when (display-graphic-p)
    (highlight-indent-guides-mode 1)))
(add-hook 'prog-mode-hook #'my-emacs-enable-indent-guides)

(defun my-emacs-breadcrumb ()
  "Return the cached project path and current mode for the header line."
  (format "  %s  ›  %s"
          (or my-emacs-breadcrumb-path (buffer-name))
          (format-mode-line mode-name)))

(defvar-local my-emacs-breadcrumb-path nil)
(defun my-emacs-update-breadcrumb ()
  "Cache the file path relative to its project."
  (when buffer-file-name
    (let ((project (project-current)))
      (setq-local my-emacs-breadcrumb-path
                  (abbreviate-file-name
                   (if project
                       (file-relative-name buffer-file-name (project-root project))
                     buffer-file-name))))
    (setq-local header-line-format '(:eval (my-emacs-breadcrumb)))))

(add-hook 'find-file-hook #'my-emacs-update-breadcrumb)

(define-derived-mode my-emacs-dashboard-mode special-mode "My-Emacs"
  "Read-only mode for the my-emacs dashboard.")

(defun my-emacs-dashboard ()
  "Show the startup dashboard and recent files."
  (interactive)
  (let ((buffer (get-buffer-create "*my-emacs*")))
    (with-current-buffer buffer
      (let ((inhibit-read-only t))
        (erase-buffer)
        (my-emacs-dashboard-mode)
        (insert "\n  my-emacs\n")
        (insert "  ─────────────────────────────────────\n\n")
        (insert "  ")
        (insert-text-button "Find file" 'action (lambda (_) (call-interactively #'find-file)))
        (insert "   ")
        (insert-text-button "Projects" 'action (lambda (_) (call-interactively #'project-switch-project)))
        (insert "   ")
        (insert-text-button "Layers" 'action (lambda (_) (my-emacs-describe-layers)))
        (insert "\n\n  Recent files\n\n")
        (dolist (file (seq-take recentf-list 8))
          (insert "  ")
          (let ((path file))
            (insert-text-button (abbreviate-file-name path)
                                'follow-link t
                                'action (lambda (_) (find-file path))))
          (insert "\n"))
        (goto-char (point-min))))
    (switch-to-buffer buffer)))

(defun my-emacs-dashboard-on-start ()
  "Show the dashboard when startup would otherwise show scratch."
  (when (and (not noninteractive)
             (eq (current-buffer) (get-buffer "*scratch*")))
    (my-emacs-dashboard)))

(add-hook 'emacs-startup-hook #'my-emacs-dashboard-on-start)
(define-key my-emacs-leader-map (kbd "f D") #'my-emacs-dashboard)

(provide 'my-emacs-appearance)
;;; appearance.el ends here
