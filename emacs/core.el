;;; core.el --- my-emacs base settings -*- lexical-binding: t; -*-

(setq package-enable-at-startup nil)
(setq user-emacs-directory
      (file-name-as-directory
       (expand-file-name "my-emacs/"
                         (or (getenv "XDG_STATE_HOME") "~/.local/state/"))))
(make-directory user-emacs-directory t)
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file nil 'nomessage))

(setq evil-want-keybinding nil
      evil-want-C-u-scroll nil
      evil-default-state 'normal
      which-key-idle-delay 0.4
      inhibit-startup-screen t
      completion-styles '(orderless basic)
      completion-category-overrides '((file (styles partial-completion))))

(require 'evil)
(require 'which-key)
(require 'vertico)
(require 'orderless)
(require 'marginalia)
(require 'consult)
(require 'project)
(require 'subr-x)
(require 'compile)
(evil-mode 1)
(which-key-mode 1)
(vertico-mode 1)
(marginalia-mode 1)
(savehist-mode 1)
(save-place-mode 1)
(recentf-mode 1)
(show-paren-mode 1)
(electric-pair-mode 1)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'prog-mode-hook #'hl-line-mode)

(defvar-local my-emacs-format-function nil)
(defvar-local my-emacs-test-function nil)
(defvar-local my-emacs-format-on-save nil)

(defun my-emacs-toggle-format-on-save ()
  "Toggle formatting on save for the current buffer."
  (interactive)
  (unless (functionp my-emacs-format-function)
    (user-error "No formatter configured for this buffer"))
  (setq my-emacs-format-on-save (not my-emacs-format-on-save))
  (message "Format on save %s" (if my-emacs-format-on-save "enabled" "disabled")))

(defun my-emacs-maybe-format ()
  (when (and my-emacs-format-on-save (functionp my-emacs-format-function))
    (my-emacs-format-buffer)))

(add-hook 'before-save-hook #'my-emacs-maybe-format)

(defun my-emacs-format-buffer ()
  "Format the current buffer using its language layer."
  (interactive)
  (unless (functionp my-emacs-format-function)
    (user-error "No formatter configured for this buffer"))
  (funcall my-emacs-format-function))

(defun my-emacs-run-tests ()
  "Run tests using the current language layer."
  (interactive)
  (unless (functionp my-emacs-test-function)
    (user-error "No test command configured for this buffer"))
  (funcall my-emacs-test-function))

(defun my-emacs-format-with (program &rest args)
  "Replace the buffer with successful output from PROGRAM and ARGS."
  (unless (executable-find program)
    (user-error "Formatter not found: %s" program))
  (let ((output (generate-new-buffer " *my-emacs-format*"))
        (stderr (make-temp-file "my-emacs-format-")))
    (unwind-protect
        (let ((status (apply #'call-process-region
                             (point-min) (point-max) program nil
                             (list output stderr) nil args)))
          (unless (equal status 0)
            (user-error "%s failed: %s" program
                        (with-temp-buffer
                          (insert-file-contents stderr)
                          (string-trim (buffer-string)))))
          (replace-buffer-contents output))
      (kill-buffer output)
      (delete-file stderr))))

(defun my-emacs-project-command (command)
  "Run COMMAND in the current project using a compilation buffer."
  (let* ((project (project-current))
         (default-directory (if project (project-root project) default-directory)))
    (compilation-start command 'compilation-mode
                       (lambda (_) "*my-emacs tests*"))))

(defvar my-emacs-leader-map (make-sparse-keymap "Leader"))
(defun my-emacs-leader-prefix (key label)
  "Create a leader prefix for KEY with LABEL."
  (let ((map (make-sparse-keymap label)))
    (define-key my-emacs-leader-map (kbd key) map)
    map))

(let ((files (my-emacs-leader-prefix "f" "Files"))
      (buffers (my-emacs-leader-prefix "b" "Buffers"))
      (windows (my-emacs-leader-prefix "w" "Windows"))
      (projects (my-emacs-leader-prefix "p" "Projects"))
      (search (my-emacs-leader-prefix "s" "Search")))
  (define-key files (kbd "f") #'find-file)
  (define-key files (kbd "s") #'save-buffer)
  (define-key files (kbd "r") #'consult-recent-file)
  (define-key buffers (kbd "b") #'consult-buffer)
  (define-key buffers (kbd "k") #'kill-current-buffer)
  (define-key windows (kbd "w") #'other-window)
  (define-key windows (kbd "s") #'split-window-below)
  (define-key windows (kbd "v") #'split-window-right)
  (define-key windows (kbd "d") #'delete-window)
  (define-key projects (kbd "f") #'project-find-file)
  (define-key projects (kbd "p") #'project-switch-project)
  (define-key projects (kbd "c") #'project-compile)
  (define-key search (kbd "p") #'consult-ripgrep)
  (define-key search (kbd "l") #'consult-line))

(let ((mode (my-emacs-leader-prefix "m" "Mode")))
  (define-key mode (kbd "f") #'my-emacs-format-buffer)
  (define-key mode (kbd "t") #'my-emacs-run-tests))

(define-key my-emacs-leader-map (kbd "SPC") #'execute-extended-command)
(dolist (map (list evil-normal-state-map evil-visual-state-map evil-motion-state-map))
  (define-key map (kbd "SPC") my-emacs-leader-map))

(defun my-emacs-toggle-theme ()
  "Toggle between the built-in Modus light and dark themes."
  (interactive)
  (let ((next (if (memq 'modus-operandi custom-enabled-themes)
                  'modus-vivendi 'modus-operandi)))
    (mapc #'disable-theme custom-enabled-themes)
    (load-theme next t)))

(load-theme 'modus-operandi t)
(my-emacs-leader-prefix "t" "Toggles")
(define-key my-emacs-leader-map (kbd "t t") #'my-emacs-toggle-theme)

(provide 'my-emacs-core)
;;; core.el ends here

(define-key my-emacs-leader-map (kbd "t f") #'my-emacs-toggle-format-on-save)
