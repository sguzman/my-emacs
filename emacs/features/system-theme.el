;;; system-theme.el --- Follow desktop appearance -*- lexical-binding: t; -*-

(require 'subr-x)

(defvar my-emacs-theme-mode 'system
  "Theme selection for this session, either system, light or dark.")
(defvar my-emacs-theme-appearance nil
  "The last appearance applied by my-emacs.")
(defvar my-emacs-theme--listener nil)
(defvar my-emacs-theme--timer nil)

(defun my-emacs-theme--portal-appearance (value)
  "Translate a portal VALUE, including D-Bus variants, to an appearance."
  (while (consp value)
    (setq value (car value)))
  (pcase value
    (1 'dark)
    (2 'light)
    (_ nil)))

(defun my-emacs-theme--dbus-available-p ()
  "Return non-nil when this Emacs can use D-Bus on Linux."
  (and (eq system-type 'gnu/linux)
       (condition-case nil (require 'dbus nil t) (error nil))))

(defun my-emacs-theme--portal-read ()
  "Read the desktop portal preference when D-Bus is available."
  (when (my-emacs-theme--dbus-available-p)
    (condition-case nil
        (my-emacs-theme--portal-appearance
         (dbus-call-method
          :session "org.freedesktop.portal.Desktop"
          "/org/freedesktop/portal/desktop"
          "org.freedesktop.portal.Settings" "Read" :timeout 800
          "org.freedesktop.appearance" "color-scheme"))
      (error nil))))

(defun my-emacs-theme--darkman-read ()
  "Read Darkman's current mode when its command is available."
  (when-let ((program (executable-find "darkman")))
    (condition-case nil
        (with-timeout (2 nil)
          (with-temp-buffer
            (when (eq 0 (process-file program nil t nil "get"))
              (pcase (string-trim (buffer-string))
                ("dark" 'dark)
                ("light" 'light)))))
      (error nil))))

(defun my-emacs-theme--system-appearance ()
  "Return the desktop preference, falling back to Darkman."
  (or (my-emacs-theme--portal-read)
      (my-emacs-theme--darkman-read)))

(defun my-emacs-theme-apply (appearance)
  "Apply the Modus theme for APPEARANCE."
  (when (memq appearance '(light dark))
    (let ((theme (if (eq appearance 'dark) 'modus-vivendi 'modus-operandi)))
      (unless (and (eq appearance my-emacs-theme-appearance)
                   (memq theme custom-enabled-themes))
        (mapc #'disable-theme (copy-sequence custom-enabled-themes))
        (load-theme theme t)
        (setq my-emacs-theme-appearance appearance)
        (dolist (frame (frame-list))
          (my-emacs-apply-font frame))))))

(defun my-emacs-theme-sync ()
  "Refresh the theme when following the system, using dark as a fallback."
  (when (eq my-emacs-theme-mode 'system)
    (my-emacs-theme-apply (or (my-emacs-theme--system-appearance) 'dark))))

(defun my-emacs-theme-set-mode (mode)
  "Select MODE for this session."
  (interactive
   (list (intern (completing-read "Theme mode: " '("system" "light" "dark") nil t))))
  (unless (memq mode '(system light dark))
    (user-error "Expected system, light or dark"))
  (setq my-emacs-theme-mode mode)
  (if (eq mode 'system)
      (my-emacs-theme-sync)
    (my-emacs-theme-apply mode))
  (when (called-interactively-p 'interactive)
    (message "Theme mode: %s" mode)))

(defun my-emacs-toggle-theme ()
  "Switch to the opposite theme for this session."
  (interactive)
  (my-emacs-theme-set-mode
   (if (eq my-emacs-theme-appearance 'dark) 'light 'dark))
  (message "Theme override: %s" my-emacs-theme-mode))

(defun my-emacs-theme-follow-system ()
  "Resume following the desktop appearance."
  (interactive)
  (my-emacs-theme-set-mode 'system)
  (message "Theme mode: system"))

(defun my-emacs-theme--portal-changed (namespace key value)
  "Handle a desktop portal setting change."
  (when (and (eq my-emacs-theme-mode 'system)
             (equal namespace "org.freedesktop.appearance")
             (equal key "color-scheme"))
    (if-let ((appearance (my-emacs-theme--portal-appearance value)))
        (my-emacs-theme-apply appearance)
      (run-at-time 0 nil #'my-emacs-theme-sync))))

(defun my-emacs-theme-stop ()
  "Remove the appearance listener and fallback timer."
  (when (timerp my-emacs-theme--timer)
    (cancel-timer my-emacs-theme--timer))
  (setq my-emacs-theme--timer nil)
  (when my-emacs-theme--listener
    (condition-case nil
        (dbus-unregister-object my-emacs-theme--listener)
      (error nil)))
  (setq my-emacs-theme--listener nil))

(defun my-emacs-theme-start ()
  "Follow the desktop preference and watch for changes."
  (my-emacs-theme-stop)
  (if noninteractive
      (my-emacs-theme-apply 'dark)
    (when (and (eq system-type 'gnu/linux) (require 'dbus nil t))
      (setq my-emacs-theme--listener
            (condition-case nil
                (dbus-register-signal
                 :session "org.freedesktop.portal.Desktop"
                 "/org/freedesktop/portal/desktop"
                 "org.freedesktop.portal.Settings" "SettingChanged"
                 #'my-emacs-theme--portal-changed)
              (error nil))))
    (my-emacs-theme-sync)
    ;; Also catch Darkman changes when the portal does not send signals.
    (when (eq system-type 'gnu/linux)
      (setq my-emacs-theme--timer (run-at-time 60 60 #'my-emacs-theme-sync))
      (add-hook 'kill-emacs-hook #'my-emacs-theme-stop))))

(define-key my-emacs-leader-map (kbd "t a") #'my-emacs-theme-follow-system)
(my-emacs-theme-start)

(provide 'my-emacs-system-theme)
;;; system-theme.el ends here
