;;; help.el --- Searchable help -*- lexical-binding: t; -*-

(require 'helpful)

(defun my-emacs-describe-layers ()
  "Display enabled and available language layers."
  (interactive)
  (with-help-window "*my-emacs layers*"
    (princ "Enabled layers\n\n")
    (dolist (name my-emacs-enabled-layers) (princ (format "  %s\n" name)))
    (princ "\nAvailable layers\n\n")
    (dolist (name my-emacs-available-layers) (princ (format "  %s\n" name)))
    (princ "\nChange layers in the Nix profile, then rebuild.\n")))

(my-emacs-leader-prefix "h" "Help")
(define-key my-emacs-leader-map (kbd "h f") #'helpful-callable)
(define-key my-emacs-leader-map (kbd "h v") #'helpful-variable)
(define-key my-emacs-leader-map (kbd "h k") #'helpful-key)
(define-key my-emacs-leader-map (kbd "h o") #'helpful-symbol)
(define-key my-emacs-leader-map (kbd "h m") #'describe-mode)
(define-key my-emacs-leader-map (kbd "h b") #'describe-bindings)
(define-key my-emacs-leader-map (kbd "h l") #'my-emacs-describe-layers)

(provide 'my-emacs-help)
;;; help.el ends here
