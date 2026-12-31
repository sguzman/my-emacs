;;; navigation.el --- Trees, layouts and window menus -*- lexical-binding: t; -*-

(require 'persp-mode)
(require 'transient)
(setq persp-auto-save-opt 1
      persp-auto-resume-time 0)
(persp-mode 1)

(with-eval-after-load 'treemacs
  (require 'treemacs-evil)
  (treemacs-follow-mode 1))
(autoload 'treemacs "treemacs" nil t)

(transient-define-prefix my-emacs-window-menu ()
  "Manage windows."
  [["Move"
    ("h" "Left" windmove-left :transient t)
    ("j" "Down" windmove-down :transient t)
    ("k" "Up" windmove-up :transient t)
    ("l" "Right" windmove-right :transient t)]
   ["Arrange"
    ("s" "Split below" split-window-below :transient t)
    ("v" "Split right" split-window-right :transient t)
    ("d" "Delete" delete-window :transient t)
    ("+" "Grow" enlarge-window :transient t)
    ("-" "Shrink" shrink-window :transient t)
    ("=" "Balance" balance-windows :transient t)]])

(transient-define-prefix my-emacs-buffer-menu ()
  "Navigate buffers."
  [["Buffers"
    ("n" "Next" next-buffer :transient t)
    ("p" "Previous" previous-buffer :transient t)
    ("b" "Select" consult-buffer)
    ("k" "Kill" kill-current-buffer)]])

(my-emacs-leader-prefix "l" "Layouts")
(define-key my-emacs-leader-map (kbd "l l") #'persp-switch)
(define-key my-emacs-leader-map (kbd "l n") #'persp-next)
(define-key my-emacs-leader-map (kbd "l p") #'persp-prev)
(define-key my-emacs-leader-map (kbd "l d") #'persp-kill-without-buffers)
(define-key my-emacs-leader-map (kbd "l s") #'persp-save-state-to-file)
(define-key my-emacs-leader-map (kbd "l r") #'persp-load-state-from-file)
(define-key my-emacs-leader-map (kbd "f t") #'treemacs)
(define-key my-emacs-leader-map (kbd "w .") #'my-emacs-window-menu)
(define-key my-emacs-leader-map (kbd "b .") #'my-emacs-buffer-menu)

(provide 'my-emacs-navigation)
;;; navigation.el ends here
