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

(setq inhibit-startup-screen t)
(savehist-mode 1)
(save-place-mode 1)
(recentf-mode 1)

(provide 'my-emacs-core)
;;; core.el ends here
