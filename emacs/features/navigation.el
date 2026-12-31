;;; navigation.el --- Trees, layouts and window menus -*- lexical-binding: t; -*-

(require 'persp-mode)
(require 'transient)
(require 'avy)

;; Use the same directions for word movement and half-screen scrolling.
(dolist (map (list evil-motion-state-map evil-normal-state-map evil-visual-state-map))
  (define-key map (kbd "M-j") #'evil-backward-word-begin)
  (define-key map (kbd "M-l") #'evil-forward-word-begin)
  (define-key map (kbd "M-i") #'evil-scroll-up)
  (define-key map (kbd "M-k") #'evil-scroll-down))

;; Label visible targets using the home row on the Torix.
(setq avy-keys '(?a ?s ?d ?f ?g ?h ?j ?k ?l))
(define-key my-emacs-leader-map (kbd "j") #'avy-goto-word-0)
(define-key my-emacs-leader-map (kbd "k") #'avy-goto-line)
(define-key my-emacs-leader-map (kbd "J") #'avy-goto-char-timer)

;; Torix navigation uses an inverted T in normal and visual states.
;; Keep the operator state's i prefix for inner text objects such as diw.
(dolist (map (list evil-motion-state-map evil-normal-state-map evil-visual-state-map))
  (define-key map (kbd "i") #'evil-previous-line)
  (define-key map (kbd "j") #'evil-backward-char)
  (define-key map (kbd "k") #'evil-next-line)
  (define-key map (kbd "l") #'evil-forward-char))
(define-key evil-normal-state-map (kbd "h") #'evil-insert)
;; Visual state normally uses i for inner objects and I for insertion.
(define-key evil-visual-state-map (kbd "I") evil-inner-text-objects-map)
(define-key evil-visual-state-map (kbd "h") #'evil-insert)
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
    ("i" "Up" windmove-up :transient t)
    ("j" "Left" windmove-left :transient t)
    ("k" "Down" windmove-down :transient t)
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
